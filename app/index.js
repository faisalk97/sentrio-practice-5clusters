import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import morgan from 'morgan';
import apiRoutes from './src/routes/api.js';
import { getHelloResponse, getHealthCheck } from './src/controllers/hello.js';

const app = express();
const port = process.env.PORT || 8002;
const appId = process.env.APP_ID || "1";
const appName = process.env.APP_NAME || `App ${appId}`;

// Middlewares
// Disable HSTS and CSP upgrade-insecure-requests for plain HTTP browser compatibility
app.use(helmet({
  contentSecurityPolicy: false,
  hsts: false
}));
app.use(cors());
app.use(morgan('combined'));
app.use(express.json());

// Root & Health check routes (Direct)
app.get('/', getHelloResponse);
app.get('/health', getHealthCheck);
app.get('/api/v1/health', getHealthCheck);

// Main API Router (Direct)
app.use('/api/v1', apiRoutes);

// ALB Path Prefix Compatibility Routing (e.g., /app1/*, /app2/*, etc.)
// When ALB forwards /app1/api/v1/hello to target group, Express handles it seamlessly
for (let i = 1; i <= 5; i++) {
  const prefix = `/app${i}`;
  app.get(`${prefix}`, getHelloResponse);
  app.get(`${prefix}/health`, getHealthCheck);
  app.get(`${prefix}/api/v1/health`, getHealthCheck);
  app.use(`${prefix}/api/v1`, apiRoutes);
}

// 404 Handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: `Route ${req.originalUrl} not found on ${appName}`,
    app: appName,
    appId
  });
});

// Global Error Handler
app.use((err, req, res, next) => {
  console.error("Unhandled Error:", err);
  res.status(500).json({
    success: false,
    message: "Internal Server Error",
    error: err.message,
    app: appName
  });
});

app.listen(port, () => {
  console.log(`🚀 [${appName}] Server running on port ${port} (Environment: ${process.env.NODE_ENV || 'development'})`);
});
