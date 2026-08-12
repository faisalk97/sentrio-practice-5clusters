import { sendSuccessResponse } from '../utils/response.js';

export const getHelloResponse = (req, res) => {
  const appId = process.env.APP_ID || "1";
  const appName = process.env.APP_NAME || `App ${appId}`;
  const clusterName = process.env.CLUSTER_NAME || `sentrio-practice-cluster-${appId}`;

  return sendSuccessResponse({
    res,
    status: 200,
    message: `Hello World from ${appName}`,
    data: {
      appId,
      appName,
      cluster: clusterName,
      greeting: `Hello World from ${appName}`,
      hostname: process.env.HOSTNAME || "localhost",
      environment: process.env.NODE_ENV || "development",
      requestPath: req.originalUrl
    }
  });
};

export const getHealthCheck = (req, res) => {
  const appId = process.env.APP_ID || "1";
  const appName = process.env.APP_NAME || `App ${appId}`;

  return res.status(200).json({
    status: "UP",
    app: appName,
    appId,
    timestamp: new Date().toISOString()
  });
};
