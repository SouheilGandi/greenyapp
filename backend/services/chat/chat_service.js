import { ChatConversation } from "#models/chat/chat_conversation.js";
import { ChatMessage } from "#models/chat/chat_message.js";

const RETENTION_DAYS = 7;

export const getRetentionDays = () => RETENTION_DAYS;

//Get all user messages
export const getMessagesForUser = async (userId) => {
  return ChatMessage.find({ userId }).sort({ createdAt: 1 }).lean();
};

const computeExpireAtForConversation = async (userId) => {
  const first = await ChatMessage.findOne({ userId })
    .sort({ createdAt: 1 })
    .lean();

  if (first && first.expireAt) {
    return first.expireAt;
  }
  //no msgs yet -> 7 days from now
  const now = new Date();
  const expire = new Date(now);
  expire.setDate(expire.getDate() + RETENTION_DAYS);
  return expire;
};

//create msg
export const createChatMessage = async ({
  userId,
  senderRole,
  senderId,
  text,
}) => {
  const expireAt = await computeExpireAtForConversation(userId);
  const doc = await ChatMessage.create({
    userId,
    senderRole,
    senderId,
    text,
    expireAt,
  });

  await ChatConversation.findOneAndUpdate(
    { userId },
    {
      userId,
      lastMessageAt: doc.createdAt,
      lastMessageText: doc.text,
      lastMessageSenderRole: senderRole,
    },
    { upsert: true, new: true, setDefaultsOnInsert: true }
  );

  return doc;
};

//mark cnv as read by admin
export const markAdminReadConversation = async (userId) => {
  const now = new Date();
  await ChatConversation.findOneAndUpdate(
    { userId },
    { userId, lastAdminReadAt: now },
    { upsert: true }
  );
};

//mark cnv as read by user
export const markUserReadConversation = async (userId) => {
  const now = new Date();
  await ChatConversation.findOneAndUpdate(
    { userId },
    {
      userId,
      lastUserReadAt: now,
    },
    {
      upsert: true,
    }
  );
};

//admin: unread counts + last message preview
export const getAdminConversationOverview = async () => {
  const convs = await ChatConversation.find({}).lean();

  const results = await Promise.all(
    convs.map(async (conv) => {
      // If  we have a conversation without userId, skip it
      if (!conv.userId) {
        console.warn(
          "🟡 [getAdminConversationOverview] Skipping conversation without userId:",
          conv._id ? conv._id.toString() : "(no _id)"
        );
        return null;
      }

      const lastAdminReadAt = conv.lastAdminReadAt || new Date(0);

      const unreadForAdmin = await ChatMessage.countDocuments({
        userId: conv.userId,
        senderRole: "user",
        createdAt: { $gt: lastAdminReadAt },
      });

      return {
        userId: conv.userId.toString(),
        unreadForAdmin,
        lastMessageText: conv.lastMessageText || "",
        lastMessageAt: conv.lastMessageAt || null,
        lastMessageSenderRole: conv.lastMessageSenderRole || null,
      };
    })
  );

  // Filter out the nulls from invalid conversations
  return results.filter((r) => r !== null);
};

export const getConversationRetentionInfo = async (userId) => {
  const expireAt = await computeExpireAtForConversation(userId);
  const now = new Date();

  const diffMs = expireAt.getTime() - now.getTime();
  // ceil to whole days, min 0
  const daysRemaining = Math.max(0, Math.ceil(diffMs / (1000 * 60 * 60 * 24)));

  return {
    retentionDays: RETENTION_DAYS,
    daysRemaining,
    expireAt,
  };
};
