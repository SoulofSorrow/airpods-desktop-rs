import { flushPromises, mount } from "@vue/test-utils";
import { describe, expect, it, vi } from "vitest";

import { i18n } from "../i18n";
import type { Settings, UpdateInfo } from "../types";

const settings: Settings = {
  languageLocale: "en",
  appearanceMode: "system",
  autoRun: false,
  automaticEarDetection: true,
  popupOnLidOpen: true,
  rssiMin: -80,
  deviceAddress: 0,
  trayIconBattery: "disable",
  skippedVersion: "",
  includePrereleases: true,
  quickConnect: false,
  audioAutoConnect: false,
  quickConnectDevice: "",
  lowAudioLatency: false,
  taskbarBattery: "disable",
  earDetectionMode: "bothPods",
  resumeLimitMinutes: 0,
  lowBatteryWarning: true,
  knownDevices: [],
  shortcutPopup: "",
  shortcutConnect: "",
  autoSwitchOutput: false,
  muteMicWhenRemoved: false,
};

const checkUpdate = vi.fn<() => Promise<UpdateInfo | null>>();

vi.mock("@tauri-apps/plugin-opener", () => ({ openUrl: vi.fn() }));
vi.mock("../api", () => ({
  api: {
    settings: async () => settings,
    appInfo: async () => ({ version: "0.8.0", repository: "x", locale: "en", locales: ["en"] }),
    update: async () => null,
    pairedDevices: async () => [],
    audioDevices: async () => [],
    batteryHistory: async () => ({ samples: [] }),
    checkUpdate: () => checkUpdate(),
  },
  events: {
    settingsChanged: async () => () => undefined,
    settingsSection: async () => () => undefined,
    update: async () => () => undefined,
    updateProgress: async () => () => undefined,
  },
}));

const { default: Settings } = await import("../settings/Settings.vue");

async function openAbout() {
  const wrapper = mount(Settings, { global: { plugins: [i18n] } });
  await flushPromises();
  const about = wrapper.findAll("nav button").find((button) => button.text() === "About");
  expect(about).toBeDefined();
  await about?.trigger("click");
  await flushPromises();
  return wrapper;
}

describe("Settings update check", () => {
  it("says the app is up to date when no newer release exists", async () => {
    checkUpdate.mockResolvedValueOnce(null);
    const wrapper = await openAbout();
    await wrapper.find("button.check-update").trigger("click");
    await flushPromises();
    expect(checkUpdate).toHaveBeenCalledOnce();
    expect(wrapper.find(".update-status").text()).toBe("AirPodsDesktop is up to date");
  });

  it("shows the error and no status when the check fails", async () => {
    checkUpdate.mockRejectedValueOnce(new Error("cannot reach GitHub"));
    const wrapper = await openAbout();
    await wrapper.find("button.check-update").trigger("click");
    await flushPromises();
    expect(wrapper.find(".update-status").exists()).toBe(false);
    expect(wrapper.text()).toContain("cannot reach GitHub");
  });
});
