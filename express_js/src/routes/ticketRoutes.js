import { Router } from 'express';
import { myTickets, ticketDetail } from '../controllers/ticketController.js';
import { authenticate } from '../middleware/authMiddleware.js';
import { requireStudent } from '../middleware/roleMiddleware.js';
import { asyncHandler } from '../utils/asyncHandler.js';

const router = Router();
router.use(authenticate, requireStudent);
router.get('/', asyncHandler(myTickets));
router.get('/:kode', asyncHandler(ticketDetail));
export default router;
