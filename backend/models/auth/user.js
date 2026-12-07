import mongoose from "mongoose";
import bcrypt from "bcrypt";
import { Messages } from "#constants/messages.js";

const UserSchema = new mongoose.Schema(
  {
    firstName: {
      type: String,
      trim: true,
    },
    lastName: {
      type: String,
      trim: true,
    },
    phoneNumber: {
      type: String,
      trim: true,
    },
    email: {
      type: String,
      required: [true, Messages.EMAIL_REQUIRED],
      unique: true,
      lowercase: true,
      trim: true,
      match: [/^\S+@\S+\.\S+$/, Messages.EMAIL_BAD_FORMATTED],
    },
    password: {
      type: String,
      required: [true, Messages.PASSWORD_REQUIRED],
      minlength: [8, Messages.PASSWORD_LENGTH],
      select: false, // Do not return password by default
    },
    imageUrl: {
      type: String,
    },
    role: {
      type: String,
      enum: ["user", "admin"],
      default: "user",
    },
    tokenVersion: {
      type: Number,
      default: 0,
    },
  },
  {
    timestamps: true,
  }
);

// Hash password before saving the user document
UserSchema.pre("save", async function (next) {
  // Only run this function if password was actually modified
  if (!this.isModified("password")) return next();
  const SALT_ROUNDS = parseInt(process.env.BCRYPT_COST ?? "12", 10);
  this.password = await bcrypt.hash(this.password, SALT_ROUNDS);
  next();
});

UserSchema.methods.comparePassword = function (candidate) {
  return bcrypt.compare(candidate, this.password);
};

UserSchema.methods.invalidateAllTokens = async function () {
  this.tokenVersion += 1;
  await this.save({ validateBeforeSave: false });
};

/* ----- hide sensitive fields on JSON output ----- */
UserSchema.set("toJSON", {
  transform: (_, doc) => {
    delete doc.password;
    delete doc.__v;
    return doc;
  },
});

export const User = mongoose.model("User", UserSchema);
