//Hardcoded thresholds for sensors which will be later changed based on the user input
export const thresholds = {
  temperature: {
    warning: { min: 22, max: 28 },
    critical: { min: 18, max: 32 },
  },
  humidity: {
    warning: { min: 35, max: 75 },
    critical: { min: 30, max: 80 },
  },
  water_level: {
    warning: { min: 20, max: 90 },
    critical: { min: 10, max: 95 },
  },
  ph_level: {
    warning: { min: 5.8, max: 7.2 },
    critical: { min: 5.5, max: 7.5 },
  },
};
