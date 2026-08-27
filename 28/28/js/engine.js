import { PLACE_ORDER, PLACES } from "./places.js";

const STORAGE_KEY = "plaza.lazer.state.v1";
const CONTROLLABLE = new Set(["light", "climate", "media", "fan", "switch", "cover", "lock"]);

function defaultDeviceState(device) {
  switch (device.kind) {
    case "light":
    case "fan":
    case "media":
    case "occupancy":
    case "leak":
    case "contact":
    case "switch":
      return false;
    case "lock":
      return true;
    case "cover":
      return "open";
    case "climate":
      return { on: false, temp: 24 };
    default:
      return false;
  }
}

export function createPlaceState(place) {
  const devices = {};
  for (const device of place.devices) {
    devices[device.id] = defaultDeviceState(device);
  }
  Object.assign(devices, place.defaultDevices || {});
  return {
    mode: place.defaultMode,
    alarm: place.features.alarm ? "off" : null,
    scene: null,
    outdoorTemp: 27,
    devices,
    scenes: structuredClone(place.scenes),
    log: [{ at: Date.now(), text: `${place.name} iniciado.` }],
  };
}

export function createApp() {
  const byPlace = {};
  for (const id of PLACE_ORDER) {
    byPlace[id] = createPlaceState(PLACES[id]);
  }
  return { placeId: "condominio", byPlace };
}

export function placeOf(app) {
  return PLACES[app.placeId];
}

export function stateOf(app) {
  return app.byPlace[app.placeId];
}

export function loadApp() {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return createApp();
    const parsed = JSON.parse(raw);
    const base = createApp();
    const byPlace = { ...base.byPlace };
    for (const id of PLACE_ORDER) {
      const saved = parsed.byPlace?.[id];
      if (!saved) continue;
      byPlace[id] = {
        ...base.byPlace[id],
        ...saved,
        devices: { ...base.byPlace[id].devices, ...(saved.devices || {}) },
        scenes: sanitizeScenes(PLACES[id], saved.scenes) || base.byPlace[id].scenes,
        log: Array.isArray(saved.log) ? saved.log.slice(0, 40) : base.byPlace[id].log,
      };
    }
    return {
      placeId: PLACES[parsed.placeId] ? parsed.placeId : "condominio",
      byPlace,
    };
  } catch {
    return createApp();
  }
}

export function saveApp(app) {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(app));
}

function patchPlace(app, updater) {
  const next = structuredClone(app);
  next.byPlace[next.placeId] = updater(next.byPlace[next.placeId]);
  return next;
}

export function switchPlace(app, placeId) {
  if (!PLACES[placeId]) return app;
  const next = structuredClone(app);
  next.placeId = placeId;
  return next;
}

export function setDevice(app, id, value) {
  const place = placeOf(app);
  const device = place.devices.find((d) => d.id === id);
  const room = device ? place.rooms[device.room].name : id;
  return patchPlace(app, (state) => ({
    ...state,
    scene: null,
    devices: { ...state.devices, [id]: value },
    log: [
      { at: Date.now(), text: `${room}: ${device?.name || id} → ${labelValue(device, value)}` },
      ...state.log,
    ].slice(0, 40),
  }));
}

export function applyScene(app, sceneId) {
  const scene = scenesOf(app).find((s) => s.id === sceneId);
  if (!scene) return app;
  return patchPlace(app, (state) => ({
    ...state,
    mode: scene.apply.mode,
    alarm: scene.apply.alarm ?? state.alarm,
    scene: scene.id,
    devices: { ...state.devices, ...scene.apply.devices },
    log: [
      { at: Date.now(), text: `Cena “${scene.name}” aplicada.` },
      ...state.log,
    ].slice(0, 40),
  }));
}

export function scenesOf(app) {
  return stateOf(app).scenes || placeOf(app).scenes;
}

export function isControllable(device) {
  return CONTROLLABLE.has(device.kind);
}

function sanitizeScenes(place, scenes) {
  if (!Array.isArray(scenes)) return null;
  const ids = new Set(place.devices.map((d) => d.id));
  return scenes.map((scene) => ({
    id: String(scene.id || `cena_${Date.now()}`),
    name: String(scene.name || "Cena").slice(0, 40),
    hint: String(scene.hint || "").slice(0, 80),
    apply: {
      mode: place.modeLabels[scene.apply?.mode] ? scene.apply.mode : place.defaultMode,
      alarm: scene.apply?.alarm,
      devices: Object.fromEntries(
        Object.entries(scene.apply?.devices || {}).filter(([id]) => ids.has(id))
      ),
    },
  }));
}

export function snapshotDevices(app) {
  const place = placeOf(app);
  const state = stateOf(app);
  const devices = {};
  for (const device of place.devices) {
    if (!isControllable(device)) continue;
    devices[device.id] = structuredClone(state.devices[device.id]);
  }
  return devices;
}

export function saveScene(app, scene) {
  const place = placeOf(app);
  const next = {
    id: scene.id || `cena_${Date.now()}`,
    name: (scene.name || "Nova cena").trim().slice(0, 40) || "Nova cena",
    hint: (scene.hint || "").trim().slice(0, 80),
    apply: {
      mode: place.modeLabels[scene.apply?.mode] ? scene.apply.mode : place.defaultMode,
      devices: scene.apply?.devices || {},
    },
  };
  return patchPlace(app, (state) => {
    const scenes = structuredClone(state.scenes || place.scenes);
    const index = scenes.findIndex((item) => item.id === next.id);
    if (index >= 0) scenes[index] = next;
    else scenes.push(next);
    return {
      ...state,
      scenes,
      scene: next.id,
      log: [{ at: Date.now(), text: `Cena “${next.name}” ${index >= 0 ? "salva" : "criada"}.` }, ...state.log].slice(0, 40),
    };
  });
}

export function deleteScene(app, sceneId) {
  const scene = scenesOf(app).find((item) => item.id === sceneId);
  if (!scene) return app;
  return patchPlace(app, (state) => ({
    ...state,
    scene: state.scene === sceneId ? null : state.scene,
    scenes: (state.scenes || []).filter((item) => item.id !== sceneId),
    log: [{ at: Date.now(), text: `Cena “${scene.name}” excluída.` }, ...state.log].slice(0, 40),
  }));
}

export function restoreScenes(app) {
  const place = placeOf(app);
  return patchPlace(app, (state) => ({
    ...state,
    scene: null,
    scenes: structuredClone(place.scenes),
    log: [{ at: Date.now(), text: "Cenas restauradas ao padrão." }, ...state.log].slice(0, 40),
  }));
}

export function resetPlace(app) {
  const place = placeOf(app);
  const next = structuredClone(app);
  const scenes = structuredClone(stateOf(app).scenes || place.scenes);
  const restored = createPlaceState(place);
  restored.scenes = scenes;
  restored.log = [{ at: Date.now(), text: "Estado restaurado ao padrão do simulador." }];
  next.byPlace[next.placeId] = restored;
  return next;
}

export function roomHasLightOn(app, roomId) {
  const place = placeOf(app);
  const state = stateOf(app);
  return place.devices.some(
    (d) => d.room === roomId && d.kind === "light" && Boolean(state.devices[d.id])
  );
}

export function roomClimate(app, roomId) {
  const place = placeOf(app);
  const ac = place.devices.find((d) => d.room === roomId && d.kind === "climate");
  return ac ? stateOf(app).devices[ac.id] : null;
}

export function powerWatts(app) {
  const place = placeOf(app);
  const state = stateOf(app);
  return place.devices.reduce((sum, device) => {
    const value = state.devices[device.id];
    if (!device.watts) return sum;
    if (device.kind === "climate") return sum + (value?.on ? device.watts : 0);
    if (value === true) return sum + device.watts;
    return sum;
  }, 0);
}

export function lightsOnCount(app) {
  const place = placeOf(app);
  const state = stateOf(app);
  return place.devices.filter((d) => d.kind === "light" && state.devices[d.id]).length;
}

export function occupancyCount(app) {
  const place = placeOf(app);
  const state = stateOf(app);
  return place.devices.filter((d) => d.kind === "occupancy" && state.devices[d.id]).length;
}

export function leakAlert(app) {
  return Boolean(stateOf(app).devices.vazamento);
}

export function alarmLabel(alarm) {
  return { off: "Desarmado", night: "Noturno", away: "Ausente" }[alarm] || alarm;
}

export function modeLabel(place, mode) {
  return place.modeLabels[mode] || mode;
}

function labelValue(device, value) {
  if (!device) return String(value);
  if (device.kind === "climate") return value?.on ? `${value.temp} °C` : "desligado";
  if (device.kind === "cover") return value === "open" ? "aberta" : "fechada";
  if (device.kind === "lock") return value ? "travado" : "liberado";
  return value ? "ligado" : "desligado";
}
