import express from 'express';
import { askJiji, healthCheck } from '../controllers/jijiController';
import { optionalAuth } from '../middleware/auth';

const router = express.Router();

// Health check endpoint
router.get('/health', healthCheck);

// Main Jiji endpoint
router.post('/ask-jiji', optionalAuth, askJiji);

export default router;
