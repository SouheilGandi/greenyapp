import { setAction, getActions } from "#services/actions/action_service.js";
import { sendSuccess, sendError } from "#utils/response.js";
import { Messages } from "#constants/messages.js";
import { HttpStatus } from "#constants/http_status.js";

export const getRoomActions = async (req, res) => {
  try {
    const { roomId } = req.params;
    const actions = await getActions(req.user.id, roomId);
    sendSuccess(res, Messages.ACTIONS_SENT, { actions });
  } catch (e) {
    sendError(res, e.message, HttpStatus.INTERNAL_SERVER_ERROR);
  }
};

export const toggleAction = async (req, res) => {
  try {
    const { roomId, name } = req.params;
    const { state } = req.body;
    const doc = await setAction(req.user.id, roomId, name, state);
    sendSuccess(res, Messages.ACTION_UPDATED, { action: doc });
  } catch (e) {
    sendError(res, e.message, HttpStatus.INTERNAL_SERVER_ERROR);
  }
};
