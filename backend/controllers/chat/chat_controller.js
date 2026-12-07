import { HttpStatus } from "#constants/http_status.js";
import { Messages } from "#constants/messages.js";
import {
  createChatMessage,
  getMessagesForUser,
  getRetentionDays,
  markAdminReadConversation,
  markUserReadConversation,
  getAdminConversationOverview,
  getConversationRetentionInfo,
} from "#services/chat/chat_service.js";
import { sendError, sendSuccess } from "#utils/response.js";

export async function getUserChat(req, res) {
  try {
    const userId = req.user.id;
    const messages = await getMessagesForUser(userId);
    //mark as read
    await markUserReadConversation(userId);

    const retentionInfo = await getConversationRetentionInfo(userId);

    return sendSuccess(
      res,
      Messages.CHAT_FETCHED,
      {
        messages,
        retentionDays: retentionInfo.retentionDays,
        daysRemaining: retentionInfo.daysRemaining,
      },
      HttpStatus.OK
    );
  } catch (e) {
    console.error("Get User Chat error : ", e);
    return sendError(
      res,
      Messages.CHAT_FAILED_TO_FETCH,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}

export const sendUserMessage = (io) => {
  return async (req, res) => {
    try {
      const userId = req.user.id;
      const { text } = req.body;
      const trimmed = text?.toString().trim();
      if (!trimmed) {
        return sendError(
          res,
          Messages.MESSAGE_REQUIRED,
          HttpStatus.BAD_REQUEST
        );
      }
      const message = await createChatMessage({
        userId,
        senderRole: "user",
        senderId: userId,
        text: trimmed,
      });
      if (io) {
        io.to("admins").emit("chat:new_message", {
          userId,
          message,
        });
      }
      return sendSuccess(
        res,
        Messages.MESSAGE_SENT,
        {
          message,
        },
        HttpStatus.CREATED
      );
    } catch (error) {
      console.error("sendUserMessage error:", error);
      return sendError(
        res,
        Messages.MESSAGE_FAILED_TO_SEND,
        HttpStatus.INTERNAL_SERVER_ERROR
      );
    }
  };
};

export async function getAdminChatWithUser(req, res) {
  try {
    const { userId } = req.params;

    if (!userId) {
      return sendError(res, Messages.USER_ID_REQUIRED, HttpStatus.BAD_REQUEST);
    }

    const messages = await getMessagesForUser(userId);

    //mark as read
    await markAdminReadConversation(userId);

    const retentionInfo = await getConversationRetentionInfo(userId);

    return sendSuccess(
      res,
      Messages.CHAT_FETCHED,
      {
        messages,
        retentionDays: retentionInfo.retentionDays,
        daysRemaining: retentionInfo.daysRemaining,
      },
      HttpStatus.OK
    );
  } catch (error) {
    console.error("getAdminChatWithUser error:", error);
    return sendError(
      res,
      Messages.CHAT_FAILED_TO_FETCH,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}

export const sendAdminMessageToUser = (io) => {
  return async (req, res) => {
    try {
      const adminId = req.user.id;
      const { userId } = req.params;
      const { text } = req.body;
      if (!userId) {
        return sendError(
          res,
          Messages.USER_ID_REQUIRED,
          HttpStatus.BAD_REQUEST
        );
      }
      const trimmed = text?.toString().trim();
      if (!trimmed) {
        return sendError(
          res,
          Messages.MESSAGE_REQUIRED,
          HttpStatus.BAD_REQUEST
        );
      }
      const message = await createChatMessage({
        userId,
        senderRole: "admin",
        senderId: adminId,
        text: trimmed,
      });
      //notify users+admins
      if (io) {
        io.to(`user:${userId}`).emit("chat:new_message", {
          userId,
          message,
        });
        io.to("admins").emit("chat:new_message", {
          userId,
          message,
        });
      }
      return sendSuccess(
        res,
        Messages.MESSAGE_SENT,
        {
          message,
        },
        HttpStatus.CREATED
      );
    } catch (error) {
      console.error("sendAdminMessageToUser error:", error);
      return sendError(
        res,
        Messages.MESSAGE_FAILED_TO_SEND,
        HttpStatus.INTERNAL_SERVER_ERROR
      );
    }
  };
};

export async function getAdminChatOverview(req, res) {
  try {
    const conversations = await getAdminConversationOverview();
    return sendSuccess(
      res,
      Messages.CHAT_FETCHED,
      { conversations },
      HttpStatus.OK
    );
  } catch (error) {
    console.error("getAdminChatOverview error:", error);
    return sendError(
      res,
      Messages.CHAT_FAILED_TO_FETCH,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}

export async function markAdminChatAsRead(req, res) {
  try {
    const { userId } = req.params;
    await markAdminReadConversation(userId);

    return sendSuccess(res, Messages.CHAT_MARKED_AS_READ, {}, HttpStatus.OK);
  } catch (error) {
    console.error("markAdminChatAsRead error:", error);
    return sendError(
      res,
      Messages.CHAT_FAILED_TO_MARK_AS_READ,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}

export async function markUserChatAsRead(req, res) {
  try {
    const { userId } = req.user.id;
    await markUserReadConversation(userId);

    return sendSuccess(res, Messages.CHAT_MARKED_AS_READ, {}, HttpStatus.OK);
  } catch (error) {
    console.error("markUserChatAsRead error:", error);
    return sendError(
      res,
      Messages.CHAT_FAILED_TO_MARK_AS_READ,
      HttpStatus.INTERNAL_SERVER_ERROR
    );
  }
}
