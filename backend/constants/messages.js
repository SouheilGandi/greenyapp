export const Messages = {
  // Generic
  INTERNAL_ERROR: "An internal error occurred.",

  //User
  EMAIL_REQUIRED: "Email is required.",
  PASSWORD_REQUIRED: "Password is required.",
  EMAIL_BAD_FORMATTED: "Please use a valid email address.",
  PASSWORD_LENGTH: "Password must be at least 8 characters long.",
  USER_NOT_FOUND: "User not found.",

  // Auth / login
  ID_TOKEN_REQUIRED: "ID token is required.",
  MALFORMED_ID_TOKEN: "Malformed ID token.",
  INVALID_ID_TOKEN: "Invalid or expired ID token.",
  LOGIN_SUCCESS: "Login successful.",
  INVALID_CREDENTIALS: "Invalid email or password.",
  MISSING_FIELDS: "Email and password are required.",

  //Access token
  ACCESS_TOKEN_REQUIRED: "Access token is required.",
  INVALID_ACCESS_TOKEN: "Invalid or expired access token.",
  ACCESS_TOKEN_EXPIRED: "Access token has expired.",

  // Refresh token
  REFRESH_TOKEN_REQUIRED: "Refresh token required.",
  REFRESH_TOKEN_UNRECOGNIZED: "Refresh token not recognized or expired.",
  INVALID_REFRESH_TOKEN: "Invalid or expired refresh token.",
  REFRESH_SUCCESS: "Tokens refreshed successfully.",

  // Password reset
  INVALID_EMAIL_ADDRESS: "Invalid email address.",
  PASSWORD_RESET_EMAIL_SENT: "Password reset email sent successfully.",
  EMAIL_BAD_FORMATTED: "The email address is badly formatted.",
  NO_USER_FOUND: "No user found with this email address.",

  VERIFICATION_CODE_REQUIRED: "Verification code is required.",
  VERIFICATION_SUCCESS: "Verification successful.",
  INVALID_VERIFICATION_CODE: "Invalid verification code.",
  VERIFICATION_CODE_EXPIRED: "Verification code has expired.",
  ERROR_VERIFYING_RESET_CODE: "Error verifying the reset code.",

  //logout
  LOGOUT_SUCCESS: "Logout successful.",

  //Monitoring
  MONITORING_DATA_NOT_FOUND: "Monitoring data not found.",
  MONITORING_DATA_SENT: "Monitoring data sent successfully.",

  //Warnings and critical alerts
  CRITICAL_SENSOR_TITLE: "Critical alert caused by {sensor}",
  WARNING_SENSOR_TITLE: "Warning related to {sensor}",
  SENSOR_OUT_OF_RANGE: "{sensor}={value} is outside safe range ({min}–{max}).",
  SENSOR_APPROACHING_LIMITS:
    "{sensor}={value} is approaching limits ({min}–{max}).",

  //Room
  MISSING_ROOM_NAME: "Room name is required.",
  ROOM_CREATED: "Room created successfully.",
  INVALID_ROOM_ID: "Invalid room ID.",
  ROOM_DATA_SENT: "Room data sent successfully.",
  ROOM_DATA_NOT_FOUND: "Room data not found.",
  ROOMS_DATA_SENT: "Rooms data sent successfully.",
  ROOM_NOT_FOUND_OR_FORBIDDEN: "Room not found or access forbidden.",
  ROOM_MODE_UPDATED: "Room mode updated successfully.",

  //Alerts
  ALERTS_SENT: "Alerts sent successfully.",

  //Threshold
  INVALID_ID: "Invalid ID or more.",
  SENSOR_NAME_REQUIRED: "Sensor name is required.",
  INVALID_THRESHOLD_ORDER: "Invalid threshold order.",
  INVALID_THRESHOLD_VALUES: "Invalid threshold values.",
  MISSING_THRESHOLD_FIELDS: "Missing required threshold fields.",
  THRESHOLD_UPDATED: "Threshold created or updated successfully.",
  THRESHOLD_NOT_FOUND_OR_FORBIDDEN: "Threshold not found or access forbidden.",
  THRESHOLD_DELETED: "Threshold deleted successfully.",
  THRESHOLDS_FETCHED: "Thresholds fetched successfully.",
  ALL_THRESHOLDS_DELETED: "All thresholds deleted successfully.",

  //OTP
  OTP_GENERATION_FAILED: "Failed to generate OTP",
  OTP_GENERATED: "OTP generated successfully.",

  //Disease detection
  sendToYoloModel: "Image sent to YOLO model for detection.",

  //Thresholds
  THRESHOLD_VALUES_REQUIRED: "At least one threshold value must be provided",
  NUMBER_MUST_BE_PROVIDED: "must be a number if provided",
  CANNOT_BE_GREATER_THAN: "cannot be greater than",
  CANNOT_BE_LESS_THAN: "cannot be less than",
};
