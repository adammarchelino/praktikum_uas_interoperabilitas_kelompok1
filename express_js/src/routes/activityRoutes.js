import { Router } from 'express';
import { listActivities, detailActivity } from '../controllers/activityController.js';
import { asyncHandler } from '../utils/asyncHandler.js';

const router = Router();
router.get('/', asyncHandler(listActivities));
router.get('/:id', asyncHandler(detailActivity));
export default router;
