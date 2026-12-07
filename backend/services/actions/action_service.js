import { Action } from "#models/actions/action.js";
import { rt_database } from "#fb/admin";

// toggle & broadcast
export async function setAction(userId, roomId, name, state) {
  // upsert DB
  //TODO : only push the actions to RTDB , no need to have actions documents in MongoDB
  const doc = await Action.findOneAndUpdate(
    { userId, roomId, name },
    { state, requestedAt: new Date() },
    { new: true, upsert: true, setDefaultsOnInsert: true }
  );

  // push to RTDB
  const path = `users/${userId}/rooms/${roomId}/actions/${name}`;
  await rt_database.ref(path).set({ state, ts: Date.now() });

  return doc;
}

export async function getActions(userId, roomId) {
  const list = await Action.find({ userId, roomId }).lean();
  return list.length
    ? list
    : ["waterflow", "nutrientA", "nutrientB", "phDown"].map((n) => ({
        userId,
        roomId,
        name: n,
        state: "off",
      }));
}
