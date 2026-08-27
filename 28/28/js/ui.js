import { devicesForRoom, firstRoomId, PLACE_ORDER, PLACES } from "./places.js";
import {
  alarmLabel,
  applyScene,
  deleteScene,
  isControllable,
  leakAlert,
  lightsOnCount,
  loadApp,
  modeLabel,
  occupancyCount,
  placeOf,
  powerWatts,
  resetPlace,
  restoreScenes,
  roomClimate,
  roomHasLightOn,
  saveApp,
  saveScene,
  scenesOf,
  setDevice,
  snapshotDevices,
  stateOf,
  switchPlace,
} from "./engine.js";

let app = loadApp();
const selectedByPlace = {
  condominio: "piscina",
  apartamento: "living",
};

const clockEl = document.querySelector("#clock");
const chipsEl = document.querySelector("#chips");
const scenesEl = document.querySelector("#scenes");
const roomsEl = document.querySelector("#rooms");
const floorEl = document.querySelector("#floor");
const detailEl = document.querySelector("#detail");
const statsEl = document.querySelector("#stats");
const logEl = document.querySelector("#log");
const placesEl = document.querySelector("#places");
const brandTitle = document.querySelector("#brand-title");
const brandSub = document.querySelector("#brand-sub");
const brandMark = document.querySelector("#brand-mark");
const layoutEl = document.querySelector(".layout");
const mobileNavEl = document.querySelector(".mobile-nav");
const TAB_KEY = "plaza.lazer.tab";
const MOBILE_TABS = new Set(["cenas", "planta", "controles"]);

function isMobileLayout() {
  return window.matchMedia("(max-width: 900px)").matches;
}

function setMobileTab(tab) {
  if (!MOBILE_TABS.has(tab)) tab = "planta";
  layoutEl.dataset.tab = tab;
  for (const btn of mobileNavEl.querySelectorAll("[data-tab]")) {
    const active = btn.dataset.tab === tab;
    btn.classList.toggle("active", active);
    if (active) btn.setAttribute("aria-current", "page");
    else btn.removeAttribute("aria-current");
  }
  try {
    sessionStorage.setItem(TAB_KEY, tab);
  } catch {
    /* ignore quota / private mode */
  }
}

function restoreMobileTab() {
  let tab = "planta";
  try {
    tab = sessionStorage.getItem(TAB_KEY) || "planta";
  } catch {
    tab = "planta";
  }
  setMobileTab(tab);
}

function selectedRoom() {
  return selectedByPlace[app.placeId];
}

function tickClock() {
  clockEl.textContent = new Date().toLocaleString("pt-BR", {
    weekday: "short",
    hour: "2-digit",
    minute: "2-digit",
  });
}

function renderBrand() {
  const place = placeOf(app);
  brandTitle.textContent = place.name;
  brandSub.textContent = place.subtitle;
  brandMark.textContent = place.mark;
  brandMark.classList.toggle("condo", place.id === "condominio");
  document.title = `${place.name} — Automação`;
}

function renderPlaces() {
  if (PLACE_ORDER.length < 2) {
    placesEl.hidden = true;
    placesEl.innerHTML = "";
    return;
  }
  placesEl.hidden = false;
  placesEl.innerHTML = PLACE_ORDER.map((id) => {
    const place = PLACES[id];
    return `<button class="place-btn ${app.placeId === id ? "active" : ""}" data-place="${id}">${place.shortName || place.name}</button>`;
  }).join("");
}

function renderChips() {
  const place = placeOf(app);
  const state = stateOf(app);
  const leak = place.features.leak && leakAlert(app);
  const alarm = place.features.alarm
    ? `<span class="chip"><span class="dot ${state.alarm === "off" ? "off" : "alarm"} ${state.alarm === "night" ? "night" : ""}"></span>Alarme <b>${alarmLabel(state.alarm)}</b></span>`
    : "";
  const occupancy = place.features.occupancy
    ? `<span class="chip">Presença <b>${occupancyCount(app)}</b></span>`
    : "";
  chipsEl.innerHTML = `
    <span class="chip"><span class="dot ${state.mode === "away" || state.mode === "closed" ? "off" : ""}"></span><b>${modeLabel(place, state.mode)}</b></span>
    ${alarm}
    <span class="chip">Carga <b>${powerWatts(app)} W</b></span>
    <span class="chip">Luzes <b>${lightsOnCount(app)}</b></span>
    ${occupancy}
    ${leak ? `<span class="chip warn">Vazamento na lavanderia</span>` : ""}
  `;
}

function renderScenes() {
  const state = stateOf(app);
  const rows = scenesOf(app)
    .map(
      (scene) => `
      <div class="scene-row">
        <button class="scene ${state.scene === scene.id ? "active" : ""}" data-scene="${scene.id}">
          ${escapeHtml(scene.name)}
          <small>${escapeHtml(scene.hint || "Cena")}</small>
        </button>
        <button class="icon-btn" type="button" data-edit-scene="${scene.id}" title="Editar cena">✎</button>
      </div>`
    )
    .join("");
  scenesEl.innerHTML = `${rows}
    <button class="scene scene-add" type="button" id="new-scene">
      + Nova cena
      <small>Salva luzes, ar e equipamentos atuais</small>
    </button>`;
}

function escapeHtml(value) {
  return String(value)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

function renderRooms() {
  const place = placeOf(app);
  roomsEl.innerHTML = Object.values(place.rooms)
    .map((room) => {
      const lit = roomHasLightOn(app, room.id);
      return `
        <button class="room-btn ${selectedRoom() === room.id ? "active" : ""}" data-room="${room.id}">
          ${room.name}${lit ? " · aceso" : ""}
          <small>${room.subtitle}</small>
        </button>`;
    })
    .join("");
}

function renderFloor() {
  const place = placeOf(app);
  const rooms = place.floorplan.rooms
    .map((box) => {
      const room = place.rooms[box.id];
      const lit = roomHasLightOn(app, box.id);
      const selected = selectedRoom() === box.id;
      const climate = roomClimate(app, box.id);
      const extra =
        climate?.on
          ? `<text class="plan-note${box.nested ? " nested" : ""}" x="${box.labelX}" y="${box.labelY + (box.nested ? 26 : 40)}">${climate.temp} °C</text>`
          : "";
      const surface = box.surface ? ` ${box.surface}` : "";
      return `
        <g data-room="${box.id}" style="cursor:pointer">
          <rect class="room-shape${surface} ${lit ? "lit" : ""} ${selected ? "selected" : ""} ${box.nested ? "nested" : ""}"
            x="${box.x}" y="${box.y}" width="${box.w}" height="${box.h}" rx="16" />
          <text class="room-label ${lit ? "lit" : ""} ${box.nested ? "nested" : ""}" x="${box.labelX}" y="${box.labelY}">${box.label || room.name}</text>
          ${extra}
        </g>
      `;
    })
    .join("");

  floorEl.innerHTML = `
    <div class="floor-canvas">
    <svg viewBox="${place.floorplan.viewBox}" role="img" aria-label="Planta de ${place.name}">
      <text class="plan-note" x="${place.floorplan.noteX}" y="${place.floorplan.noteY}">${place.floorplan.note}</text>
      ${rooms}
    </svg>
    </div>
  `;
}

function kindLabel(kind) {
  return {
    light: "Iluminação",
    climate: "Clima",
    cover: "Cortina",
    occupancy: "Presença",
    fan: "Ventilação",
    media: "Mídia",
    contact: "Abertura",
    leak: "Segurança",
    lock: "Acesso",
    switch: "Equipamento",
  }[kind];
}

function renderDetail() {
  const place = placeOf(app);
  const room = place.rooms[selectedRoom()];
  const devices = devicesForRoom(place, room.id);
  const state = stateOf(app);
  detailEl.innerHTML = `
    <div class="room-head">
      <h3>${room.name}</h3>
      <p>${room.subtitle}</p>
    </div>
    <div class="cards">
      ${devices.map((device) => deviceCard(device, state)).join("")}
    </div>
  `;
}

function deviceCard(device, state) {
  const value = state.devices[device.id];
  if (device.kind === "climate") {
    return `
      <div class="card">
        <div class="card-row">
          <div>
            <div class="name">${device.name}</div>
            <div class="kind">${kindLabel(device.kind)}</div>
          </div>
          <button class="toggle ${value.on ? "on" : ""}" data-toggle="${device.id}" aria-label="Ligar ar"></button>
        </div>
        <div class="temp">
          <input type="range" min="${device.min}" max="${device.max}" value="${value.temp}" data-temp="${device.id}" ${value.on ? "" : "disabled"} />
          <span>${value.temp} °C</span>
        </div>
      </div>`;
  }
  if (device.kind === "cover") {
    const open = value === "open";
    return `
      <div class="card">
        <div class="card-row">
          <div>
            <div class="name">${device.name}</div>
            <div class="kind">${open ? "Aberta" : "Fechada"}</div>
          </div>
          <button class="toggle ${open ? "on" : ""}" data-cover="${device.id}"></button>
        </div>
      </div>`;
  }
  if (device.kind === "lock") {
    const locked = Boolean(value);
    return `
      <div class="card">
        <div class="card-row">
          <div>
            <div class="name">${device.name}</div>
            <div class="kind">${locked ? "Travado" : "Liberado"}</div>
          </div>
          <button class="toggle ${locked ? "on" : ""}" data-toggle="${device.id}"></button>
        </div>
      </div>`;
  }
  const on = Boolean(value);
  return `
    <div class="card">
      <div class="card-row">
        <div>
          <div class="name">${device.name}</div>
          <div class="kind">${kindLabel(device.kind)}</div>
        </div>
        <button class="toggle ${on ? "on" : ""}" data-toggle="${device.id}"></button>
      </div>
    </div>`;
}

function renderStats() {
  const place = placeOf(app);
  statsEl.innerHTML = `
    <div class="stat"><b>${place.name}</b><span>${place.statsLine}</span></div>
    <div class="stat"><b>${place.devices.length}</b><span>pontos de automação</span></div>
    <div class="stat"><b>${(powerWatts(app) / 1000).toFixed(2)} kW</b><span>demanda instantânea</span></div>
    <div class="stat"><b>${stateOf(app).outdoorTemp} °C</b><span>temperatura externa (sim)</span></div>
  `;
}

function renderLog() {
  logEl.innerHTML = stateOf(app)
    .log.slice(0, 8)
    .map((item) => {
      const time = new Date(item.at).toLocaleTimeString("pt-BR", { hour: "2-digit", minute: "2-digit" });
      return `<li>${time} — ${item.text}</li>`;
    })
    .join("");
}

function render() {
  tickClock();
  renderBrand();
  renderPlaces();
  renderChips();
  renderScenes();
  renderRooms();
  renderFloor();
  renderDetail();
  renderStats();
  renderLog();
  saveApp(app);
}

function commit(next) {
  app = next;
  render();
}

placesEl.addEventListener("click", (event) => {
  const btn = event.target.closest("[data-place]");
  if (!btn) return;
  commit(switchPlace(app, btn.dataset.place));
});

document.querySelector("#scenes").addEventListener("click", (event) => {
  if (event.target.closest("#new-scene")) {
    openSceneEditor(null);
    return;
  }
  const edit = event.target.closest("[data-edit-scene]");
  if (edit) {
    openSceneEditor(edit.dataset.editScene);
    return;
  }
  const btn = event.target.closest("[data-scene]");
  if (btn) commit(applyScene(app, btn.dataset.scene));
});

document.querySelector("#rooms").addEventListener("click", (event) => {
  const btn = event.target.closest("[data-room]");
  if (!btn) return;
  selectedByPlace[app.placeId] = btn.dataset.room;
  if (isMobileLayout()) setMobileTab("controles");
  render();
});

floorEl.addEventListener("click", (event) => {
  const room = event.target.closest("[data-room]");
  if (!room) return;
  selectedByPlace[app.placeId] = room.dataset.room;
  if (isMobileLayout()) setMobileTab("controles");
  render();
});

detailEl.addEventListener("click", (event) => {
  const toggle = event.target.closest("[data-toggle]");
  if (toggle) {
    const id = toggle.dataset.toggle;
    const device = placeOf(app).devices.find((d) => d.id === id);
    const current = stateOf(app).devices[id];
    if (device.kind === "climate") {
      commit(setDevice(app, id, { ...current, on: !current.on }));
    } else {
      commit(setDevice(app, id, !current));
    }
    return;
  }
  const cover = event.target.closest("[data-cover]");
  if (cover) {
    const id = cover.dataset.cover;
    const current = stateOf(app).devices[id];
    commit(setDevice(app, id, current === "open" ? "closed" : "open"));
  }
});

detailEl.addEventListener("input", (event) => {
  const slider = event.target.closest("[data-temp]");
  if (!slider) return;
  const id = slider.dataset.temp;
  const current = stateOf(app).devices[id];
  commit(setDevice(app, id, { ...current, temp: Number(slider.value) }));
});

document.querySelector("#reset").addEventListener("click", () => {
  selectedByPlace[app.placeId] = firstRoomId(placeOf(app));
  commit(resetPlace(app));
});

const modal = document.querySelector("#scene-modal");
const sceneNameEl = document.querySelector("#scene-name");
const sceneHintEl = document.querySelector("#scene-hint");
const sceneModeEl = document.querySelector("#scene-mode");
const sceneDevicesEl = document.querySelector("#scene-devices");
let editingSceneId = null;
let creatingScene = false;

function openSceneEditor(sceneId) {
  const place = placeOf(app);
  creatingScene = !sceneId;
  const scene = sceneId
    ? scenesOf(app).find((item) => item.id === sceneId)
    : {
        id: `cena_${Date.now()}`,
        name: "",
        hint: "",
        apply: { mode: place.defaultMode, devices: snapshotDevices(app) },
      };
  if (!scene) return;
  editingSceneId = scene.id;
  document.querySelector("#scene-editor-title").textContent = creatingScene ? "Nova cena" : "Editar cena";
  sceneNameEl.value = scene.name;
  sceneNameEl.placeholder = "Ex.: Festa no gourmet";
  sceneHintEl.value = scene.hint || "";
  sceneHintEl.placeholder = "Opcional";
  sceneModeEl.innerHTML = Object.entries(place.modeLabels)
    .map(([id, label]) => `<option value="${id}" ${scene.apply.mode === id ? "selected" : ""}>${label}</option>`)
    .join("");
  renderSceneDevices(scene.apply.devices || {});
  document.querySelector("#scene-delete").hidden = creatingScene;
  document.querySelector("#scene-save").textContent = creatingScene ? "Criar cena" : "Salvar";
  modal.hidden = false;
  sceneNameEl.focus();
}

function renderSceneDevices(selected) {
  const place = placeOf(app);
  sceneDevicesEl.innerHTML = Object.values(place.rooms)
    .map((room) => {
      const devices = place.devices.filter((d) => d.room === room.id && isControllable(d));
      if (!devices.length) return "";
      return `
        <section class="scene-room">
          <h4>${escapeHtml(room.name)}</h4>
          ${devices.map((device) => sceneDeviceRow(device, selected)).join("")}
        </section>`;
    })
    .join("");
}

function sceneDeviceRow(device, selected) {
  const included = Object.hasOwn(selected, device.id);
  const value = included ? selected[device.id] : null;
  if (device.kind === "climate") {
    const on = Boolean(value?.on);
    const temp = Number(value?.temp ?? 24);
    return `
      <div class="scene-device" data-scene-device="${device.id}" data-kind="climate">
        <label class="include"><input data-include type="checkbox" ${included ? "checked" : ""} /> Incluir</label>
        <div class="scene-device-main">
          <div class="name">${escapeHtml(device.name)}</div>
          <div class="kind">${kindLabel(device.kind)}</div>
          <div class="temp">
            <button class="toggle ${on ? "on" : ""}" type="button" data-scene-toggle></button>
            <input data-scene-temp type="range" min="${device.min}" max="${device.max}" value="${temp}" />
            <span data-scene-temp-label>${temp} °C</span>
          </div>
        </div>
      </div>`;
  }
  const on = device.kind === "cover" ? value === "open" : Boolean(value);
  return `
    <div class="scene-device" data-scene-device="${device.id}" data-kind="${device.kind}">
      <label class="include"><input data-include type="checkbox" ${included ? "checked" : ""} /> Incluir</label>
      <div class="scene-device-main">
        <div class="name">${escapeHtml(device.name)}</div>
        <div class="kind">${kindLabel(device.kind)}</div>
      </div>
      <button class="toggle ${on ? "on" : ""}" type="button" data-scene-toggle></button>
    </div>`;
}

function readSceneFromForm() {
  const devices = {};
  for (const row of sceneDevicesEl.querySelectorAll("[data-scene-device]")) {
    if (!row.querySelector("[data-include]")?.checked) continue;
    const id = row.dataset.sceneDevice;
    const kind = row.dataset.kind;
    const on = row.querySelector("[data-scene-toggle]")?.classList.contains("on");
    if (kind === "climate") {
      devices[id] = { on: Boolean(on), temp: Number(row.querySelector("[data-scene-temp]")?.value || 24) };
    } else if (kind === "cover") {
      devices[id] = on ? "open" : "closed";
    } else {
      devices[id] = Boolean(on);
    }
  }
  return {
    id: editingSceneId,
    name: sceneNameEl.value,
    hint: sceneHintEl.value,
    apply: { mode: sceneModeEl.value, devices },
  };
}

function closeSceneEditor() {
  editingSceneId = null;
  creatingScene = false;
  modal.hidden = true;
}

document.querySelector("#restore-scenes").addEventListener("click", () => {
  if (confirm(`Restaurar as cenas originais de ${placeOf(app).name}?`)) {
    closeSceneEditor();
    commit(restoreScenes(app));
  }
});
document.querySelector("#scene-cancel").addEventListener("click", closeSceneEditor);
modal.addEventListener("click", (event) => {
  if (event.target === modal) closeSceneEditor();
});
document.querySelector("#scene-from-state").addEventListener("click", () => {
  renderSceneDevices(snapshotDevices(app));
});
document.querySelector("#scene-save").addEventListener("click", () => {
  const draft = readSceneFromForm();
  if (!draft.name.trim()) {
    sceneNameEl.focus();
    sceneNameEl.placeholder = "Digite um nome para a cena";
    return;
  }
  const wasNew = creatingScene;
  let next = saveScene(app, draft);
  if (wasNew) next = applyScene(next, draft.id);
  commit(next);
  closeSceneEditor();
});
document.querySelector("#scene-delete").addEventListener("click", () => {
  const scene = scenesOf(app).find((item) => item.id === editingSceneId);
  if (!scene) return closeSceneEditor();
  if (confirm(`Excluir a cena “${scene.name}”?`)) {
    commit(deleteScene(app, editingSceneId));
    closeSceneEditor();
  }
});
sceneDevicesEl.addEventListener("click", (event) => {
  const toggle = event.target.closest("[data-scene-toggle]");
  if (!toggle) return;
  toggle.classList.toggle("on");
  const row = toggle.closest("[data-scene-device]");
  const include = row?.querySelector("[data-include]");
  if (include) include.checked = true;
});
sceneDevicesEl.addEventListener("input", (event) => {
  const slider = event.target.closest("[data-scene-temp]");
  if (!slider) return;
  const row = slider.closest("[data-scene-device]");
  const label = row?.querySelector("[data-scene-temp-label]");
  if (label) label.textContent = `${slider.value} °C`;
  const include = row?.querySelector("[data-include]");
  if (include) include.checked = true;
});

mobileNavEl.addEventListener("click", (event) => {
  const btn = event.target.closest("[data-tab]");
  if (!btn) return;
  setMobileTab(btn.dataset.tab);
});

restoreMobileTab();
setInterval(tickClock, 1000);
render();
