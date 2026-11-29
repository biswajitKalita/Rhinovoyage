const express = require('express');
const router = express.Router();
const catalogController = require('../controllers/catalogController');
const { protect, authorize } = require('../middleware/authMiddleware');

// ----------------------------------------------------------------------------
// 1. TOUR PACKAGES / TRIPS ROUTES
// ----------------------------------------------------------------------------

// Public: Browse tour packages
router.get('/packages', catalogController.getPackages);
router.get('/packages/:id', catalogController.getPackageById);

// Admin: Manage packages
router.post('/packages', protect, authorize('admin'), catalogController.createPackage);
router.put('/packages/:id', protect, authorize('admin'), catalogController.updatePackage);
router.patch('/packages/:id/price', protect, authorize('admin'), catalogController.adjustPackagePrice);
router.patch('/packages/:id/toggle', protect, authorize('admin'), catalogController.togglePackageStatus);
router.delete('/packages/:id', protect, authorize('admin'), catalogController.deletePackage);

// ----------------------------------------------------------------------------
// 2. FLEET / VEHICLE RENTAL CATEGORIES ROUTES
// ----------------------------------------------------------------------------

// Public: Browse fleet categories & availability
router.get('/fleet', catalogController.getFleetCategories);

// Admin: Manage fleet categories & availability
router.post('/fleet', protect, authorize('admin'), catalogController.createFleetCategory);
router.put('/fleet/:id', protect, authorize('admin'), catalogController.updateFleetCategory);
router.patch('/fleet/:id/toggle', protect, authorize('admin'), catalogController.toggleFleetCategoryStatus);
router.patch('/fleet/:id/price', protect, authorize('admin'), catalogController.adjustFleetPrice);
router.delete('/fleet/:id', protect, authorize('admin'), catalogController.deleteFleetCategory);

module.exports = router;

