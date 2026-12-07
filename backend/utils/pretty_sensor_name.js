// src/utils/prettySensorName.js
export function prettySensorName(raw = "") {
  if (!raw) return raw;
  const spaced = raw.replace(/_/g, " ");
  return spaced
    .split(" ")
    .map((w) => (w ? w[0].toUpperCase() + w.slice(1) : w))
    .join(" ");
}
