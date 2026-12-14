import { Router } from 'express';
import { submitMembership, myMembershipApplications, myMembershipApplicationDetail } from '../controllers/membershipController.js';
import { authenticate } from '../middleware/authMiddleware.js';
import { requireStudent } from '../middleware/roleMiddleware.js';
import { asyncHandler } from '../utils/asyncHandler.js';

const router = Router();
router.use(authenticate, requireStudent);
router.post('/', asyncHandler(submitMembership));
router.get('/saya', asyncHandler(myMembershipApplications));
router.get('/:id', asyncHandler(myMembershipApplicationDetail));
export default router;
