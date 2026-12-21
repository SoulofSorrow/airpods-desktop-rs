//! Looks for a newer release on GitHub and installs it when the user asks.
//!
//! The check decides whether there is an update (pre-releases and skipped versions included).
//! Installing downloads that release's `latest.json`, verifies the installer against the
//! public key compiled in through `APD_UPDATER_PUBKEY`, and runs it. Builds without the key
//! only offer the release page.

use std::sync::atomic::{AtomicBool, Ordering};
use std::time::Duration;

use apd_core::settings::Settings;
use apd_core::update::{pick_update, Version};
use tauri::{AppHandle, Emitter, Manager};

use crate::state::{AppState, UpdateInfo};
use crate::tray;

const REPOSITORY: &str = env!("CARGO_PKG_REPOSITORY");
const FIRST_CHECK: Duration = Duration::from_secs(10);
const INTERVAL: Duration = Duration::from_secs(6 * 60 * 60);
/// The minisign public key the release workflow signs installers with; set at build time.
const UPDATER_PUBKEY: Option<&str> = option_env!("APD_UPDATER_PUBKEY");

static INSTALLING: AtomicBool = AtomicBool::new(false);

#[derive(Debug, thiserror::Error)]
pub enum UpdateError {
    #[error("cannot reach GitHub: {0}")]
    Http(#[from] ureq::Error),
    #[error(transparent)]
    Parse(#[from] apd_core::update::UpdateError),
}

#[derive(Debug, thiserror::Error)]
pub enum InstallError {
    #[error("this build cannot install updates; download the installer from the release page")]
    NotSigned,
    #[error("an update is already being installed")]
    Busy,
    #[error("release {0} has no update information")]
    NotFound(String),
    #[error(transparent)]
    Updater(#[from] tauri_plugin_updater::Error),
}

/// Whether this build can verify and install updates.
#[must_use]
pub fn can_install() -> bool {
    cfg!(windows) && UPDATER_PUBKEY.is_some_and(|key| !key.trim().is_empty())
}

fn manifest_url(version: &str) -> String {
    format!("{REPOSITORY}/releases/download/v{version}/latest.json")
}

fn api_url() -> String {
    let path = REPOSITORY.trim_start_matches("https://github.com/");
    format!("https://api.github.com/repos/{path}/releases?per_page=30")
}

/// Asks GitHub for the releases. Blocks for up to 20 seconds.
pub fn check(settings: &Settings) -> Result<Option<UpdateInfo>, UpdateError> {
    // Schannel and the Windows certificate store, like every other app on the machine.
    let tls = ureq::tls::TlsConfig::builder().provider(ureq::tls::TlsProvider::NativeTls).build();
    let agent: ureq::Agent =
        ureq::Agent::config_builder().tls_config(tls).timeout_global(Some(Duration::from_secs(20))).build().into();
    let body = agent
        .get(&api_url())
        .header("Accept", "application/vnd.github+json")
        .header("User-Agent", concat!("AirPodsDesktop/", env!("CARGO_PKG_VERSION")))
        .call()?
        .body_mut()
        .read_to_string()?;
    let current = Version::parse(env!("CARGO_PKG_VERSION")).expect("the package version is valid");
    let releases_url = format!("{REPOSITORY}/releases");
    let release = pick_update(&body, &releases_url, &current, settings.include_prereleases, &settings.skipped_version)?;
    Ok(release.map(|release| UpdateInfo {
        version: release.version.to_string(),
        url: release.url,
        notes: release.notes,
        prerelease: release.prerelease,
        installable: can_install(),
    }))
}

/// Progress of a download, sent as the `update-progress` event.
#[derive(Debug, Clone, serde::Serialize)]
pub struct Progress {
    pub downloaded: u64,
    pub total: Option<u64>,
}

/// Downloads, verifies and installs `version`, then restarts. The installer replaces the app.
pub async fn install(app: &AppHandle, version: &str) -> Result<(), InstallError> {
    use tauri_plugin_updater::UpdaterExt;

    let pubkey = UPDATER_PUBKEY.filter(|_| can_install()).ok_or(InstallError::NotSigned)?;
    if INSTALLING.swap(true, Ordering::SeqCst) {
        return Err(InstallError::Busy);
    }
    let result = async {
        let url = manifest_url(version).parse().map_err(|_| InstallError::NotFound(version.to_owned()))?;
        let update = app
            .updater_builder()
            .pubkey(pubkey)
            .endpoints(vec![url])?
            .build()?
            .check()
            .await?
            .ok_or_else(|| InstallError::NotFound(version.to_owned()))?;
        log::info!("Downloading version {} from {}", update.version, update.download_url);
        let mut downloaded = 0_u64;
        let progress_app = app.clone();
        update
            .download_and_install(
                move |chunk, total| {
                    downloaded += chunk as u64;
                    if let Err(error) = progress_app.emit("update-progress", Progress { downloaded, total }) {
                        log::debug!("Announcing the download progress failed: {error}");
                    }
                },
                || log::info!("Download finished; starting the installer."),
            )
            .await?;
        Ok(())
    }
    .await;
    INSTALLING.store(false, Ordering::SeqCst);
    if let Err(error) = &result {
        log::warn!("Installing version {version} failed: {error}");
        return result;
    }
    // The NSIS installer normally ends this process; restart in case it did not.
    app.restart();
}

/// Stores and announces the result of a check.
pub fn apply(app: &AppHandle, update: Option<UpdateInfo>) {
    let state = app.state::<AppState>();
    if state.update() == update {
        return;
    }
    let announced = state.update().map(|known| known.version);
    if let Some(update) = &update {
        log::info!("Version {} is available at {}", update.version, update.url);
        if announced.as_deref() != Some(update.version.as_str()) {
            crate::notify::update_available(app, &update.version);
        }
    }
    state.set_update(update.clone());
    if let Err(error) = app.emit("update", update) {
        log::warn!("Announcing the update failed: {error}");
    }
    tray::rebuild_menu(app);
}

/// Checks shortly after the start and then every six hours.
pub fn schedule(app: AppHandle) {
    let spawned = std::thread::Builder::new().name("update".into()).spawn(move || {
        std::thread::sleep(FIRST_CHECK);
        loop {
            match check(&app.state::<AppState>().settings()) {
                Ok(update) => apply(&app, update),
                Err(error) => log::warn!("Update check failed: {error}"),
            }
            std::thread::sleep(INTERVAL);
        }
    });
    if let Err(error) = spawned {
        log::error!("Starting the update check failed: {error}");
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn builds_the_api_url_from_the_repository() {
        assert_eq!(api_url(), "https://api.github.com/repos/SoulofSorrow/airpods-desktop-rs/releases?per_page=30");
    }

    #[test]
    fn points_at_the_manifest_of_the_chosen_release() {
        assert_eq!(
            manifest_url("0.8.1"),
            "https://github.com/SoulofSorrow/airpods-desktop-rs/releases/download/v0.8.1/latest.json"
        );
    }
}
