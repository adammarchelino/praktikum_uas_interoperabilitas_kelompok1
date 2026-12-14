import { Router } from 'express';
import {
  listUkm,
  detailUkm,
  createUkm,
  updateUkm,
  deleteUkm,
  listDivisi,
  listUkmActivities,
} from '../controllers/ukmController.js';
import { authenticate } from '../middleware/authMiddleware.js';
import { allowRoles } from '../middleware/roleMiddleware.js';
import { asyncHandler } from '../utils/asyncHandler.js';

const router = Router();
const pengelolaUkm = [authenticate, allowRoles('kemahasiswaan')];

router.get('/', asyncHandler(listUkm));
router.post('/', ...pengelolaUkm, asyncHandler(createUkm));
router.get('/:id/divisi', asyncHandler(listDivisi));
router.get('/:id/kegiatan', asyncHandler(listUkmActivities));
router.get('/:id', asyncHandler(detailUkm));
router.put('/:id', ...pengelolaUkm, asyncHandler(updateUkm));
router.delete('/:id', ...pengelolaUkm, asyncHandler(deleteUkm));

export default router;
