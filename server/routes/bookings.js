const express = require('express');
const { 
  createBooking, 
  getUserBookings, 
  getAllBookings, 
  updateBookingStatus, 
  setBookingQuote,
  deleteBooking,
  assignDriver,
  assignCar,
  completeBooking,
  adminSetDriverPayout,
  adminSetFleetPayout,
  driverUpdateTripStatus,
  getBookingInvoice,
  syncSheetsToGoogle
} = require('../controllers/bookingController');
const { protect, authorize, optionalProtect } = require('../middleware/authMiddleware');

const router = express.Router();

router.post('/sync-sheets', protect, authorize('admin'), syncSheetsToGoogle);
router.post('/', optionalProtect, createBooking);
router.get('/my-bookings', protect, getUserBookings);
router.get('/', protect, authorize('admin'), getAllBookings);
router.put('/:id/status', protect, authorize('admin'), updateBookingStatus);
router.put('/:id/quote', protect, authorize('admin'), setBookingQuote);
router.put('/:id/driver-status', protect, driverUpdateTripStatus);
router.put('/:id/driver-payout', protect, authorize('admin'), adminSetDriverPayout);
router.put('/:id/fleet-payout', protect, authorize('admin'), adminSetFleetPayout);
router.put('/:id/complete', protect, completeBooking);
router.get('/:id/invoice', optionalProtect, getBookingInvoice);
router.put('/:id/assign-driver', protect, authorize('admin'), assignDriver);
router.put('/:id/assign-car', protect, authorize('admin'), assignCar);
router.delete('/:id', protect, authorize('admin'), deleteBooking);

module.exports = router;
