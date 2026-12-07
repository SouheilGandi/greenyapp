/**
 *choose if we have to use production-grade cookies or localhost
 *prod:samesite=none + secure (https required by browsers)
 *local:samesite=lax + secure=false(so cookies works over http)
 */
export function cookieSecurityFromReq(req) {
  const origin = req.headers.origin || "";
  const isLocal = origin.includes("localhost") || origin.includes("127.0.0.1");
  return {
    sameSite: isLocal ? "lax" : "none",
    secure: !isLocal,
  };
}

/**
 * build the base cookie options for refresh cookies (HttpOnly)
 * HttpOnly = JS cannot read the cookie (safer)
 */
export function baseHttpOnlyCookieOptions(req) {
  const { sameSite, secure } = cookieSecurityFromReq(req);
  return {
    httpOnly: true,
    sameSite,
    secure,
  };
}

/**
 * Set the refresh cookies and the persist helper ( for the saty logged in)
 */
export function setRefreshCookies(
  res,
  req,
  { refreshToken, refreshRowId, persistent }
) {
  const base = baseHttpOnlyCookieOptions(req);
  const { sameSite, secure } = cookieSecurityFromReq(req);
  const fifteenDaysMs = 15 * 24 * 60 * 60 * 1000; // 15d
  const persistentPart = persistent ? { maxAge: fifteenDaysMs } : {};

  //HttpOnly secure cookies for refresh
  res.cookie("refreshToken", refreshToken, { ...base, ...persistentPart });
  res.cookie("refreshRowId", refreshRowId, { ...base, ...persistentPart });

  // not HttpOnly cookies for persist
  res.cookie("persist", persistent ? "1" : "0", {
    httpOnly: false,
    sameSite,
    secure,
    ...persistentPart,
  });
}

//Clear all refresh-related cookies
export function clearRefreshCookies(res, req) {
  const { sameSite, secure } = cookieSecurityFromReq(req);
  res.clearCookie("refreshToken", { sameSite, secure });
  res.clearCookie("refreshRowId", { sameSite, secure });
  res.clearCookie("persist", { sameSite, secure });
}

//Read refresh token from cookies or body
export function getRefreshTokenFromReq(req) {
  return req.cookies?.refreshToken || req.body?.refreshToken || null;
}

//Read refresh row id from cookies or body
export function getRefreshRowIdFromReq(req) {
  return req.cookies?.refreshRowId || req.body?.refreshRowId || null;
}

//Return whether the user originally chose "Stay logged in"
export function getPersistPreference(req) {
  return req.cookies?.persist === "1";
}
