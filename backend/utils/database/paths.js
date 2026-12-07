export const roomBasePath = (uid, roomId) => `users/${uid}/rooms/${roomId}`;

export const getRoomPath = (uid, roomId) => roomBasePath(uid, roomId);
export const getRoomMonitoringPath = (uid, roomId) =>
  `${roomBasePath(uid, roomId)}/monitoring`;

export const getRoomAlertsPath = (uid, roomId, sensorName) =>
  `${roomBasePath(uid, roomId)}/alerts/${sensorName}`;
