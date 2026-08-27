import { CONDOMINIO } from "./condominio.js";
import { APARTAMENTO } from "./apartamento.js";

export const PLACES = {
  condominio: CONDOMINIO,
  apartamento: APARTAMENTO,
};

export const PLACE_ORDER = ["condominio", "apartamento"];

export function firstRoomId(place) {
  return Object.keys(place.rooms)[0];
}

export function devicesForRoom(place, roomId) {
  return place.devices.filter((d) => d.room === roomId);
}

export function deviceById(place, id) {
  return place.devices.find((d) => d.id === id);
}
