import "dotenv/config";
import jwt from "jsonwebtoken";
import { randomBytes, createHash } from "crypto";
import ms from "ms";
import { RefreshToken } from "#models/auth/refresh_token.js";

const jwtOpts = {};
if (process.env.JWT_ISSUER) jwtOpts.issuer = process.env.JWT_ISSUER;
if (process.env.JWT_AUDIENCE)
  jwtOpts.audience = process.env.JWT_AUDIENCE.split(",").map((s) => s.trim());

export async function generateTokens(user) {
  const accessToken = jwt.sign(
    { userId: user.id, tokenVersion: user.tokenVersion },
    process.env.ACCESS_TOKEN_SECRET,
    { ...jwtOpts, expiresIn: process.env.ACCESS_TOKEN_EXPIRE }
  );

  const refreshPlain = randomBytes(48).toString("hex");
  const refreshHash = createHash("sha256").update(refreshPlain).digest("hex");

  const rt = await RefreshToken.create({
    user: user.id,
    tokenHash: refreshHash,
    expiresAt: new Date(Date.now() + ms(process.env.REFRESH_TOKEN_EXPIRE)),
  });

  return { accessToken, refreshToken: refreshPlain, refreshRowId: rt.id };
}
