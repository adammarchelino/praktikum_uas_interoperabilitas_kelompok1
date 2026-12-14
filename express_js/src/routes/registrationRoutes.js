import { Router } from 'express';
import { registerActivity, myRegistrations } from '../controllers/registrationController.js';
import { authenticate } from '../middleware/authMiddleware.js';
import { requireStudent } from '../middleware/roleMiddleware.js';
import { asyncHandler } from '../utils/asyncHandler.js';

const router = Router();
router.use(authenticate, requireStudent);
router.post('/', asyncHandler(registerActivity));
router.get('/saya', asyncHandler(myRegistrations));
export default router;
