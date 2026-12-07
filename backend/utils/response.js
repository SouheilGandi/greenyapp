import { HttpStatus } from "#constants/http_status.js";

/**
 * senError(res, message, [status=400]) - Function to send an error response
 * -success: false - Indicates if the operation was successful
 * -message: string - The error message to be sent in the response
 * -res: object - The response object from Express
 */
export const sendError = (res, message, status = HttpStatus.BAD_REQUEST) => {
  return res.status(status).json({
    success: false,
    message,
  });
};

/**
 * senSuccess(res, message,[data={}], [status=200]) - Function to send a success response
 * - success: true - Indicates if the operation was successful
 * -data: object - The data to be sent in the response
 * -res: object - The response object from Express
 * -message: string - The success message to be sent in the response
 */
export const sendSuccess = (
  res,
  message,
  data = {},
  status = HttpStatus.OK
) => {
  return res.status(status).json({
    success: true,
    message,
    data,
  });
};
