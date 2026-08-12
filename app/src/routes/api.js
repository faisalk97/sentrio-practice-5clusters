import { Router } from 'express';
import { getHelloResponse, getHealthCheck } from '../controllers/hello.js';

const router = Router();

// API endpoint returning Hello World
router.get('/hello', getHelloResponse);

// Health check endpoint
router.get('/health', getHealthCheck);

export default router;
