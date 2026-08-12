/**
 * Response Utility Helper
 * Formats standard API success responses across the application.
 */
export const sendSuccessResponse = ({
  res,
  status = 200,
  message = "Operation successful",
  data = null,
  metadata = {}
}) => {
  return res.status(status).json({
    success: true,
    message,
    data,
    metadata: {
      timestamp: new Date().toISOString(),
      ...metadata
    }
  });
};

export const sendErrorResponse = ({
  res,
  status = 500,
  message = "Internal Server Error",
  error = null
}) => {
  return res.status(status).json({
    success: false,
    message,
    error: error?.message || error || null,
    timestamp: new Date().toISOString()
  });
};
