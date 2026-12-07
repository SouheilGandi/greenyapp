import { User } from "#models/auth/user.js";

export const updateUserProfile = async (
  userId,
  { firstName, lastName, phoneNumber },
  file,
  appUrl
) => {
  const update = {};
  if (firstName !== undefined) update.firstName = firstName;
  if (lastName !== undefined) update.lastName = lastName;
  if (phoneNumber !== undefined) update.phoneNumber = phoneNumber;

  if (file) {
    const relative = `/uploads/avatars/${file.filename}`;
    update.imageUrl = appUrl ? `${appUrl}${relative}` : relative;
  }

  const user = await User.findByIdAndUpdate(
    userId,
    { $set: update },
    { new: true }
  ).lean();
  if (!user) throw new Error("User not found");
  return user;
};
