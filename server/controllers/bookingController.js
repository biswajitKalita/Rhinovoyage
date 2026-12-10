const db = require('../config/db');
const { syncBooking } = require('../utils/sheets');
const { createNotification } = require('./notificationController');
const {
  sendBookingReceivedEmail,
  sendAdminNewBookingAlert,
  sendBookingStatusEmail,
  sendDriverTripDispatchEmail,
  sendCustomerDriverAssignedEmail
} = require('../utils/sendEmail');

// Helper to extract pickup & drop locations if not directly passed
function extractLocations(details, directPickup, directDrop) {
  let pickup = directPickup || '';
  let drop = directDrop || '';

  if (!pickup || !drop) {
    if (details && typeof details === 'string') {
      const routeMatch = details.match(/Route:\s*(?:From\s*\[(.*?)\]\s*To\s*\[(.*?)\]|From\s*(.*?)\s*To\s*(.*?)(?:\.|$))/i);
      if (routeMatch) {
        if (!pickup) pickup = (routeMatch[1] || routeMatch[3] || '').trim();
        if (!drop) drop = (routeMatch[2] || routeMatch[4] || '').trim();
      }
    }
  }
  return { pickup, drop };
}

// Helper to resolve recipient email with multi-layer fallback (userEmail -> email -> userId -> phone match)
async function resolveBookingEmail(booking) {
  if (!booking) return '';
  if (booking.userEmail && typeof booking.userEmail === 'string' && booking.userEmail.includes('@')) {
    return booking.userEmail.toLowerCase().trim();
  }
  if (booking.email && typeof booking.email === 'string' && booking.email.includes('@')) {
    return booking.email.toLowerCase().trim();
  }
  if (booking.userId && booking.userId !== 'guest') {
    try {
      const u = await db.findOne('users', { id: booking.userId });
      if (u && u.email && u.email.includes('@')) return u.email.toLowerCase().trim();
    } catch (e) { }
  }
  if (booking.phone) {
    try {
      const cleanPhone = String(booking.phone).replace(/[^0-9]/g, '');
      if (cleanPhone.length >= 7) {
        const allUsers = await db.find('users');
        const match = allUsers.find(x => x.phone && String(x.phone).replace(/[^0-9]/g, '').includes(cleanPhone.slice(-10)));
        if (match && match.email && match.email.includes('@')) return match.email.toLowerCase().trim();
      }
    } catch (e) { }
  }
  return '';
}

// @desc    Create Booking
// @route   POST /api/bookings
// @access  Public (guests can book, but authenticated users' bookings are linked to their account)
exports.createBooking = async (req, res) => {
  try {
    const {
      serviceType,
      name,
      phone,
      pickupDate,
      vehicle,
      details,
      paymentMethod,
      pickupLocation,
      dropLocation,
      returnDate,
      pickupTime,
      travelers,
      packageName,
      email
    } = req.body;

    if (!serviceType || !name || !phone || !pickupDate || !vehicle || !paymentMethod) {
      return res.status(400).json({ success: false, message: 'Please provide all required booking fields.' });
    }

    // Verify vehicle availability against live fleet catalog
    if (vehicle) {
      try {
        const fleetCategories = await db.find('fleet_categories');
        const vLower = vehicle.toLowerCase().trim();

        // 1. Exact match on name, displayName, or key
        let matchedCategory = (fleetCategories || []).find(c =>
          (c.name && c.name.toLowerCase() === vLower) ||
          (c.displayName && c.displayName.toLowerCase() === vLower) ||
          (c.key && c.key.toLowerCase() === vLower)
        );

        // 2. Prioritize 'Luxury' if 'luxury' is in string
        if (!matchedCategory && vLower.includes('luxury')) {
          matchedCategory = (fleetCategories || []).find(c => (c.key || '').toLowerCase() === 'luxury');
        }

        // 3. Match by word boundaries or key length descending
        if (!matchedCategory) {
          const sorted = [...(fleetCategories || [])].sort((a, b) => (b.key || '').length - (a.key || '').length);
          for (const cat of sorted) {
            const key = (cat.key || '').toLowerCase();
            const name = (cat.name || '').toLowerCase();
            if (key && (vLower.startsWith(key) || vLower.endsWith(key) || vLower.includes(' ' + key) || vLower.includes(key + ' '))) {
              matchedCategory = cat;
              break;
            }
            if (name && (vLower.includes(name) || name.includes(vLower))) {
              matchedCategory = cat;
              break;
            }
          }
        }

        if (!matchedCategory) {
          matchedCategory = (fleetCategories || []).find(c => c.key && vLower.includes(c.key.toLowerCase()));
        }

        if (matchedCategory && (matchedCategory.status || 'Available').trim().toLowerCase() !== 'available') {
          return res.status(400).json({
            success: false,
            message: `The selected vehicle category (${matchedCategory.displayName || matchedCategory.name || vehicle}) is currently NOT AVAILABLE for booking. Please select an available vehicle (such as Sedan or SUV).`
          });
        }
      } catch (checkErr) {
        console.warn('Vehicle availability verification warning:', checkErr.message);
      }
    }

    // Verify tour package availability against live catalog
    if (serviceType === 'tour_package' && packageName) {
      try {
        const packages = await db.find('packages');
        const pLower = packageName.toLowerCase().trim();
        const matchedPkg = (packages || []).find(p => {
          const pkgTitle = (p.title || '').toLowerCase();
          const pkgKey = (p.key || '').toLowerCase();
          return pkgTitle === pLower || pkgKey === pLower || pLower.includes(pkgKey) || pLower.includes(pkgTitle);
        });

        if (matchedPkg && (matchedPkg.status || 'Available').trim().toLowerCase() !== 'available') {
          return res.status(400).json({
            success: false,
            message: `The tour package "${matchedPkg.title || packageName}" is currently NOT AVAILABLE. Please select an active tour package.`
          });
        }
      } catch (pkgCheckErr) {
        console.warn('Package availability verification warning:', pkgCheckErr.message);
      }
    }

    const { pickup, drop } = extractLocations(details, pickupLocation, dropLocation);

    const resolvedEmail = await resolveBookingEmail({ userEmail: (email || (req.user ? req.user.email : '') || ''), email, phone, userId: req.user ? req.user.id : 'guest' });

    const bookingData = {
      serviceType,
      name,
      phone,
      pickupDate,
      vehicle,
      pickupLocation: pickup,
      dropLocation: drop,
      returnDate: returnDate || '',
      pickupTime: pickupTime || '',
      travelers: travelers || '',
      packageName: packageName || '',
      userEmail: resolvedEmail,
      details: details || '',
      paymentMethod,
      status: 'Pending',
      userId: req.user ? req.user.id : 'guest' // link to user if logged in
    };

    const newBooking = await db.insert('bookings', bookingData);
    newBooking.userEmail = resolvedEmail;

    // Sync booking creation to Google Sheet
    syncBooking(newBooking, 'create').catch(err => console.error('Booking create sheet sync error:', err));

    // Send booking received confirmation email via Brevo to customer & alert to admin in real-time
    try {
      if (newBooking.userEmail) {
        await sendBookingReceivedEmail(newBooking);
      }
      await sendAdminNewBookingAlert(newBooking);
    } catch (err) {
      console.error('Booking real-time email dispatch notice:', err.message);
    }

    // Create notifications for Admin and User
    try {
      const ref = (newBooking.id || '').toUpperCase().substring(0, 8);
      createNotification({
        forRole: 'admin',
        title: `New Booking Request #${ref}`,
        message: `${newBooking.name} requested ${newBooking.serviceType} for ${newBooking.dropLocation || newBooking.packageName || 'a trip'} on ${newBooking.pickupDate}.`,
        type: 'booking',
        link: 'admin-dashboard.html'
      }).catch(() => { });

      if (req.user && req.user.id) {
        createNotification({
          userId: req.user.id,
          title: `Booking Request Received #${ref}`,
          message: `Your booking request for ${newBooking.dropLocation || newBooking.packageName || 'your trip'} on ${newBooking.pickupDate} is received.`,
          type: 'booking',
          link: 'user-dashboard.html'
        }).catch(() => { });
      }
    } catch (e) { }

    res.status(201).json({
      success: true,
      message: 'Booking request sent successfully!',
      booking: newBooking
    });
  } catch (error) {
    console.error('Create booking controller error:', error);
    res.status(500).json({ success: false, message: 'Server error during booking creation.' });
  }
};

// @desc    Get Current User's Bookings
// @route   GET /api/bookings/my-bookings
// @access  Private
exports.getUserBookings = async (req, res) => {
  try {
    let bookings = [];
    if (req.user.role === 'driver') {
      if (req.user.verificationStatus !== 'Approved') {
        return res.status(403).json({
          success: false,
          message: 'Your driver account has not been approved yet. Please wait for administrator verification.'
        });
      }
      bookings = await db.find('bookings', { driverId: req.user.id });

      const now = Date.now();
      const enriched = bookings.map(b => {
        const { pickup, drop } = extractLocations(b.details, b.pickupLocation, b.dropLocation);

        // Privacy rule: Driver can ONLY see contact number within 2 hours of pickup (or if in progress/completed)
        let canViewContact = false;
        try {
          if (b.status === 'In Progress' || b.status === 'Completed') {
            canViewContact = true;
          } else if (b.pickupDate) {
            const timeStr = b.pickupTime || '08:00 AM';
            const pickupParsed = new Date(`${b.pickupDate} ${timeStr}`);
            const diffHours = (pickupParsed.getTime() - now) / (1000 * 60 * 60);
            if (!isNaN(diffHours) && diffHours <= 2) {
              canViewContact = true;
            }
          }
        } catch (e) { }

        // Security rule: Driver NEVER sees customer total fare or company margins.
        // Driver only sees driverPayment (their payout percentage/amount) set by admin.
        const { invoice, totalAmount, confirmedPrice, subtotal, gstAmount, baseAmount, ...safeFields } = b;

        return {
          ...safeFields,
          pickupLocation: pickup,
          dropLocation: drop,
          canViewContact,
          phone: canViewContact ? (b.phone || '') : '',
          driverPayment: Number(b.driverPayment || 0),
          driverBasePayment: Number(b.driverBasePayment || 0),
          driverExtraKmRate: Number(b.driverExtraKmRate || 15),
          driverExtraKmPayment: Number(b.driverExtraKmPayment || 0),
          extraKms: Number(b.extraKms || 0),
          driverNotes: b.driverNotes || '',
          driverPayStatus: b.driverPayStatus || 'Pending',
          driverPayMode: b.driverPayMode || 'Online'
        };
      }).sort((a, b) => new Date(b.createdAt || 0) - new Date(a.createdAt || 0));

      return res.status(200).json({ success: true, count: enriched.length, bookings: enriched });
    } else if (req.user.role === 'fleet') {
      // Find all vehicles belonging to this fleet partner
      const allCars = await db.find('cars');
      const userEmail = (req.user.email || '').toLowerCase().trim();
      const userPhone = (req.user.phone || '').trim();
      const partnerCars = allCars.filter(c => {
        const cEmail = (c.ownerEmail || '').toLowerCase().trim();
        const cPhone = (c.ownerPhone || '').trim();
        return (c.userId && c.userId === req.user.id) ||
          (userEmail && cEmail === userEmail) ||
          (userPhone && cPhone === userPhone);
      });

      const partnerPlates = partnerCars.map(c => (c.plateNumber || '').toUpperCase().trim()).filter(Boolean);
      const partnerCarIds = partnerCars.map(c => c.id).filter(Boolean);

      // Find all bookings matching fleet partner
      const allBookings = await db.find('bookings');
      bookings = allBookings.filter(b => {
        const bFleetEmail = (b.fleetPartnerEmail || '').toLowerCase().trim();
        const bFleetPhone = (b.fleetPartnerPhone || '').trim();
        const bPlate = (b.carNumber || '').toUpperCase().trim();
        const bCarId = b.carId;

        return (userEmail && bFleetEmail === userEmail) ||
          (userPhone && bFleetPhone === userPhone) ||
          (bPlate && partnerPlates.includes(bPlate)) ||
          (bCarId && partnerCarIds.includes(bCarId));
      });

      // Enrich and sanitize for fleet partner (hide customer billing/margins)
      const enriched = bookings.map(b => {
        const { pickup, drop } = extractLocations(b.details, b.pickupLocation, b.dropLocation);
        const { invoice, totalAmount, confirmedPrice, subtotal, gstAmount, baseAmount, ...safeFields } = b;
        return {
          ...safeFields,
          pickupLocation: pickup,
          dropLocation: drop,
          fleetPayment: Number(b.fleetPayment || 0),
          fleetPayStatus: b.fleetPayStatus || 'Pending',
          fleetPayMode: b.fleetPayMode || 'Online',
          fleetPayTxn: b.fleetPayTxn || '',
          fleetPaidAt: b.fleetPaidAt || null,
          fleetNotes: b.fleetNotes || '',
          carModel: b.carModel || '',
          carNumber: b.carNumber || ''
        };
      }).sort((a, b) => new Date(b.createdAt || 0) - new Date(a.createdAt || 0));

      return res.status(200).json({
        success: true,
        count: enriched.length,
        bookings: enriched,
        cars: partnerCars
      });
    } else {
      bookings = await db.find('bookings', { userId: req.user.id });
    }

    // Enrich and sort
    const enriched = bookings.map(b => {
      const { pickup, drop } = extractLocations(b.details, b.pickupLocation, b.dropLocation);
      return { ...b, pickupLocation: pickup, dropLocation: drop };
    }).sort((a, b) => new Date(b.createdAt || 0) - new Date(a.createdAt || 0));

    res.status(200).json({ success: true, count: enriched.length, bookings: enriched });
  } catch (error) {
    console.error('Get user bookings error:', error);
    res.status(500).json({ success: false, message: 'Server error retrieving bookings.' });
  }
};

// @desc    Get All Bookings
// @route   GET /api/bookings
// @access  Private/Admin
exports.getAllBookings = async (req, res) => {
  try {
    const rawBookings = await db.find('bookings'); // empty query returns all
    const enriched = rawBookings.map(b => {
      const { pickup, drop } = extractLocations(b.details, b.pickupLocation, b.dropLocation);
      return {
        ...b,
        pickupLocation: pickup,
        dropLocation: drop
      };
    }).sort((a, b) => new Date(b.createdAt || 0) - new Date(a.createdAt || 0));

    res.status(200).json({ success: true, count: enriched.length, bookings: enriched });
  } catch (error) {
    console.error('Get all bookings error:', error);
    res.status(500).json({ success: false, message: 'Server error retrieving all bookings.' });
  }
};

// @desc    Update Booking Status
// @route   PUT /api/bookings/:id/status
// @access  Private/Admin
exports.updateBookingStatus = async (req, res) => {
  try {
    const { status, confirmedPrice, totalAmount } = req.body;
    const { id } = req.params;

    const validStatuses = ['Pending', 'Approved', 'Completed', 'Cancelled'];
    if (!status || !validStatuses.includes(status)) {
      return res.status(400).json({ success: false, message: 'Please provide a valid status: Pending, Approved, Completed, or Cancelled.' });
    }

    const exists = await db.findOne('bookings', { id });
    if (!exists) {
      return res.status(404).json({ success: false, message: 'Booking not found.' });
    }

    const updateFields = { status };
    const quotedVal = confirmedPrice !== undefined ? Number(confirmedPrice) : (totalAmount !== undefined ? Number(totalAmount) : null);
    if (quotedVal !== null && !isNaN(quotedVal) && quotedVal > 0) {
      updateFields.confirmedPrice = quotedVal;
      updateFields.totalAmount = quotedVal;
      updateFields.priceConfirmedAt = new Date().toISOString();
    }

    // If marked Completed, generate invoice details if not already generated
    if (status === 'Completed' && !exists.invoice) {
      const invoiceData = createInvoiceObject({ ...exists, ...updateFields }, req.body.invoiceDetails || {});
      updateFields.invoice = invoiceData;
      updateFields.totalAmount = invoiceData.totalAmount;
      updateFields.completedAt = new Date().toISOString();
    }

    await db.update('bookings', { id }, updateFields);
    const updatedBooking = { ...exists, ...updateFields };

    // Sync booking status update to Google Sheet
    syncBooking(updatedBooking, 'update_status').catch(err => console.error('Booking status update sheet sync error:', err));

    // Send transactional status email to customer (Approved, Completed with Invoice, Cancelled)
    resolveBookingEmail(updatedBooking).then(resolvedEmail => {
      if (resolvedEmail) updatedBooking.userEmail = resolvedEmail;
      return sendBookingStatusEmail(updatedBooking, status);
    }).catch(err => console.error('Booking status email error:', err));

    // Send notification to customer
    try {
      const ref = (id || '').toUpperCase().substring(0, 8);
      const finalPrice = updatedBooking.confirmedPrice || updatedBooking.totalAmount;
      const priceNote = finalPrice ? ` Confirmed Price: ₹${Number(finalPrice).toLocaleString('en-IN')}.` : '';
      if (status === 'Approved' && exists.userId) {
        createNotification({
          userId: exists.userId,
          title: `Trip Request Confirmed! 🎉 #${ref}`,
          message: `Your journey for ${exists.dropLocation || exists.packageName || 'your trip'} on ${exists.pickupDate} has been confirmed.${priceNote}`,
          type: 'booking',
          link: 'user-dashboard.html'
        }).catch(() => { });
      } else if (status === 'Completed' && exists.userId) {
        createNotification({
          userId: exists.userId,
          title: `Journey Completed #${ref}! 🏁`,
          message: `Your journey on ${exists.pickupDate} is completed! Invoice #${updatedBooking.invoice ? updatedBooking.invoice.invoiceNumber : ref} is ready.`,
          type: 'payment',
          link: 'user-dashboard.html'
        }).catch(() => { });
      } else if (status === 'Cancelled' && exists.userId) {
        createNotification({
          userId: exists.userId,
          title: `Booking Cancelled #${ref}`,
          message: `Your booking for ${exists.pickupDate} has been cancelled.`,
          type: 'booking',
          link: 'user-dashboard.html'
        }).catch(() => { });
      }
    } catch (e) { }

    res.status(200).json({
      success: true,
      message: `Booking status updated to ${status} successfully.`,
      booking: updatedBooking
    });
  } catch (error) {
    console.error('Update booking status error:', error);
    res.status(500).json({ success: false, message: 'Server error updating booking status.' });
  }
};

// @desc    Executive / Admin sets discussed trip price for traveler dashboard
// @route   PUT /api/bookings/:id/quote
// @access  Private/Admin
exports.setBookingQuote = async (req, res) => {
  try {
    const { id } = req.params;
    const rawPrice = req.body.confirmedPrice !== undefined ? req.body.confirmedPrice : req.body.totalAmount;
    const priceNum = Number(rawPrice);

    if (isNaN(priceNum) || priceNum <= 0) {
      return res.status(400).json({ success: false, message: 'Please enter a valid agreed trip price greater than 0.' });
    }

    const exists = await db.findOne('bookings', { id });
    if (!exists) {
      return res.status(404).json({ success: false, message: 'Booking not found.' });
    }

    const updateFields = {
      confirmedPrice: priceNum,
      totalAmount: priceNum,
      priceConfirmedAt: new Date().toISOString()
    };

    if (exists.status === 'Pending' && req.body.autoApprove !== false) {
      updateFields.status = 'Approved';
    }

    await db.update('bookings', { id }, updateFields);
    const updatedBooking = { ...exists, ...updateFields };

    try {
      const ref = (id || '').toUpperCase().substring(0, 8);
      if (exists.userId) {
        createNotification({
          userId: exists.userId,
          title: `Trip Price Confirmed: ₹${priceNum.toLocaleString('en-IN')} (#${ref})`,
          message: `As discussed with our executive, your confirmed price for ${exists.dropLocation || exists.packageName || 'your trip'} is ₹${priceNum.toLocaleString('en-IN')}.`,
          type: 'payment',
          link: 'user-dashboard.html'
        }).catch(() => { });
      }
    } catch (e) { }

    res.status(200).json({
      success: true,
      message: `Confirmed trip price set to ₹${priceNum.toLocaleString('en-IN')}.`,
      booking: updatedBooking
    });
  } catch (error) {
    console.error('Set booking quote error:', error);
    res.status(500).json({ success: false, message: 'Server error saving trip price.' });
  }
};

// Helper to calculate and generate structured invoice data (GST removed as requested)
function createInvoiceObject(booking, custom = {}) {
  // Estimate standard base fare based on vehicle or service if not supplied
  let defaultBase = 3500;
  const v = (booking.vehicle || '').toLowerCase();
  if (v.includes('sedan')) defaultBase = 2800;
  else if (v.includes('suv') || v.includes('muv') || v.includes('innova')) defaultBase = 4500;
  else if (v.includes('luxury') || v.includes('fortuner')) defaultBase = 8500;
  else if (v.includes('bus') || v.includes('tempo')) defaultBase = 12000;
  else if (booking.serviceType === 'tour_package') defaultBase = 16500;

  const baseFare = custom.baseAmount !== undefined && custom.baseAmount !== '' ? Number(custom.baseAmount) : (booking.baseAmount || defaultBase);
  const extraKms = Number(custom.extraKms || 0);
  const extraKmRate = Number(custom.extraKmRate || 14);
  const extraKmCharges = Number(custom.extraKmCharges !== undefined ? custom.extraKmCharges : (extraKms * extraKmRate));
  const tollCharges = Number(custom.tollCharges || 0);
  const parkingCharges = Number(custom.parkingCharges || 0);
  const discount = Number(custom.discount || 0);

  const subtotal = Math.max(0, baseFare + extraKmCharges + tollCharges + parkingCharges - discount);
  const gstRate = 0; // GST not applied
  const cgst = 0;
  const sgst = 0;
  const gstAmount = 0;
  const totalAmount = Math.round(subtotal);

  const issueDate = new Date().toISOString();
  const invoiceNumber = custom.invoiceNumber || booking.invoiceNumber || `RV-INV-2026-${Math.floor(100000 + Math.random() * 900000)}`;

  return {
    invoiceNumber,
    issueDate,
    tripDate: booking.pickupDate,
    completedAt: issueDate,
    paymentMethod: custom.customerPayMode || custom.paymentMode || custom.paymentMethod || booking.paymentMethod || 'Online (UPI / Bank)',
    paymentTxn: custom.customerPayTxn || custom.paymentTxn || booking.paymentTxn || '',
    paymentStatus: custom.paymentStatus || 'Paid',
    distanceKm: custom.distanceKm || `${extraKms > 0 ? extraKms + 100 : 'Standard'} km`,
    baseFare,
    extraKmCharges,
    tollCharges,
    parkingCharges,
    discount,
    subtotal,
    gstRate,
    cgst,
    sgst,
    gstAmount,
    totalAmount,
    notes: custom.notes || 'Thank you for traveling with RhinoVoyage!'
  };
}

// @desc    Driver update trip status (Accept, Reject, Start, Complete)
// @route   PUT /api/bookings/:id/driver-status
// @access  Private (Assigned Driver or Admin)
exports.driverUpdateTripStatus = async (req, res) => {
  try {
    const { id } = req.params;
    const { status, extraKms, driverNotes } = req.body;

    const allowed = ['Accepted', 'Rejected', 'Declined', 'In Progress', 'Completed'];
    if (!status || !allowed.includes(status)) {
      return res.status(400).json({ success: false, message: 'Invalid trip status update.' });
    }

    const booking = await db.findOne('bookings', { id });
    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found.' });
    }

    if (req.user.role !== 'admin' && (req.user.role !== 'driver' || booking.driverId !== req.user.id)) {
      return res.status(403).json({ success: false, message: 'Unauthorized: You are not assigned to this trip.' });
    }

    const updateFields = {};
    if (status === 'Accepted') {
      updateFields.status = 'Accepted';
      updateFields.driverStatus = 'Accepted';
      updateFields.driverAcceptedAt = new Date().toISOString();
    } else if (status === 'Rejected' || status === 'Declined') {
      // Driver declined trip: unassign driver so admin can dispatch to another driver
      updateFields.driverId = '';
      updateFields.driverName = '';
      updateFields.driverStatus = 'Declined';
      updateFields.driverDeclinedAt = new Date().toISOString();
      updateFields.driverDeclinedBy = req.user.name;
      // Revert status to Approved so admin sees it needs assignment
      updateFields.status = 'Approved';
    } else if (status === 'In Progress') {
      updateFields.status = 'In Progress';
      updateFields.driverStatus = 'In Progress';
      updateFields.tripStartedAt = new Date().toISOString();
    } else if (status === 'Completed' || (booking.status === 'Completed' && (extraKms !== undefined || driverNotes !== undefined))) {
      updateFields.status = 'Completed';
      updateFields.driverStatus = 'Completed';
      if (!booking.completedAt) updateFields.completedAt = new Date().toISOString();
      if (extraKms !== undefined) updateFields.extraKms = Number(extraKms);
      if (driverNotes !== undefined) updateFields.driverNotes = driverNotes;

      // Calculate extra KM compensation differently (Base Pay + Extra KM compensation)
      const extraKmRate = Number(booking.driverExtraKmRate || 15);
      const reportedExtraKms = (extraKms !== undefined) ? Number(extraKms) : Number(booking.extraKms || 0);
      const extraKmPay = reportedExtraKms * extraKmRate;

      updateFields.driverExtraKmRate = extraKmRate;
      updateFields.driverExtraKmPayment = extraKmPay;

      const basePay = Number(booking.driverBasePayment || booking.driverPayment || 0);
      updateFields.driverBasePayment = basePay;
      updateFields.driverPayment = basePay + extraKmPay;

      if (!booking.driverPayStatus) updateFields.driverPayStatus = 'Pending';
      if (!booking.driverPayMode) updateFields.driverPayMode = 'Online';
      // Note: Driver does NOT generate invoice! Admin verifies and generates invoice & driver payout.
    }

    await db.update('bookings', { id }, updateFields);
    const updatedBooking = { ...booking, ...updateFields };

    syncBooking(updatedBooking, `driver_${status.toLowerCase()}`).catch(err => console.error('Driver status sync error:', err));

    // Send notifications for Driver Action
    try {
      const ref = (id || '').toUpperCase().substring(0, 8);
      const drvName = req.user.name || booking.driverName || 'Driver Partner';

      if (status === 'Accepted') {
        createNotification({
          forRole: 'admin',
          title: `Driver Accepted Trip #${ref}`,
          message: `${drvName} accepted the journey for ${booking.dropLocation || 'destination'}.`,
          type: 'driver',
          link: 'admin-dashboard.html'
        }).catch(() => { });

        if (booking.userId) {
          createNotification({
            userId: booking.userId,
            title: `Driver Assigned #${ref} 🚗`,
            message: `Driver partner ${drvName} has accepted your trip.`,
            type: 'driver',
            link: 'user-dashboard.html'
          }).catch(() => { });
        }
      } else if (status === 'In Progress') {
        createNotification({
          forRole: 'admin',
          title: `Trip On Road #${ref}`,
          message: `${drvName} started journey #${ref} to ${booking.dropLocation || 'destination'}.`,
          type: 'driver',
          link: 'admin-dashboard.html'
        }).catch(() => { });

        if (booking.userId) {
          createNotification({
            userId: booking.userId,
            title: `Trip Started #${ref}! 🛣️`,
            message: `Your driver partner ${drvName} is on the road. Enjoy your journey!`,
            type: 'driver',
            link: 'user-dashboard.html'
          }).catch(() => { });
        }
      } else if (status === 'Completed') {
        createNotification({
          forRole: 'admin',
          title: `Trip Completed #${ref} 🏁`,
          message: `${drvName} completed trip #${ref}. Ready for admin payout verification.`,
          type: 'driver',
          link: 'admin-dashboard.html'
        }).catch(() => { });

        if (booking.userId) {
          createNotification({
            userId: booking.userId,
            title: `Journey Completed #${ref}! 🏁`,
            message: `Your journey is complete! Thank you for choosing RhinoVoyage.`,
            type: 'payment',
            link: 'user-dashboard.html'
          }).catch(() => { });
        }

        // Send journey completed email with invoice details in real-time
        resolveBookingEmail(updatedBooking).then(resolvedEmail => {
          if (resolvedEmail) updatedBooking.userEmail = resolvedEmail;
          return sendBookingStatusEmail(updatedBooking, 'Completed');
        }).catch(err => console.error('Driver completed booking email error:', err));
      } else if (status === 'Rejected' || status === 'Declined') {
        createNotification({
          forRole: 'admin',
          title: `Driver Declined #${ref} ⚠️`,
          message: `${drvName} declined trip #${ref}. Please reassign to another driver.`,
          type: 'driver',
          link: 'admin-dashboard.html'
        }).catch(() => { });
      }
    } catch (e) { }

    res.status(200).json({
      success: true,
      message: status === 'Rejected' || status === 'Declined'
        ? 'Trip declined. The dispatch desk has been notified.'
        : `Trip status updated to ${status}.`,
      booking: updatedBooking
    });
  } catch (error) {
    console.error('Driver update trip status error:', error);
    res.status(500).json({ success: false, message: 'Server error updating trip status.' });
  }
};

// @desc    Complete Booking Journey & Generate Invoice
// @route   PUT /api/bookings/:id/complete
// @access  Private (Admin or Assigned Driver)
exports.completeBooking = async (req, res) => {
  try {
    const { id } = req.params;
    const booking = await db.findOne('bookings', { id });

    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found.' });
    }

    // Role verification: Admin or the assigned Driver
    if (req.user.role !== 'admin' && (req.user.role !== 'driver' || booking.driverId !== req.user.id)) {
      return res.status(403).json({ success: false, message: 'Unauthorized to complete this trip.' });
    }

    const invoiceData = createInvoiceObject(booking, req.body);
    const completedAt = new Date().toISOString();

    const updateData = {
      status: 'Completed',
      completedAt,
      invoice: invoiceData,
      totalAmount: invoiceData.totalAmount,
      invoiceNumber: invoiceData.invoiceNumber,
      paymentMode: req.body.customerPayMode || req.body.paymentMode || booking.paymentMode || 'Online',
      paymentTxn: req.body.customerPayTxn || req.body.paymentTxn || booking.paymentTxn || '',
      customerPayMode: req.body.customerPayMode || req.body.paymentMode || booking.customerPayMode || 'Online',
      customerPayTxn: req.body.customerPayTxn || req.body.paymentTxn || booking.customerPayTxn || '',
      driverPayment: req.body.driverPayment !== undefined ? Number(req.body.driverPayment) : (booking.driverPayment || 0),
      driverBasePayment: req.body.driverBasePayment !== undefined ? Number(req.body.driverBasePayment) : (booking.driverBasePayment || 0),
      driverExtraKmRate: req.body.driverExtraKmRate !== undefined ? Number(req.body.driverExtraKmRate) : (booking.driverExtraKmRate || 15),
      driverExtraKmPayment: req.body.driverExtraKmPayment !== undefined ? Number(req.body.driverExtraKmPayment) : (booking.driverExtraKmPayment || 0),
      extraKms: req.body.extraKms !== undefined ? Number(req.body.extraKms) : (booking.extraKms || 0),
      driverNotes: req.body.driverNotes !== undefined ? req.body.driverNotes : (booking.driverNotes || ''),
      driverPayStatus: req.body.driverPayStatus || booking.driverPayStatus || 'Pending',
      driverPayMode: req.body.driverPayMode || booking.driverPayMode || 'Online',
      driverPayTxn: req.body.driverPayTxn || booking.driverPayTxn || '',
      driverPaidAt: req.body.driverPayStatus === 'Paid' && !booking.driverPaidAt ? new Date().toISOString() : booking.driverPaidAt,
      fleetPayment: req.body.fleetPayment !== undefined ? Number(req.body.fleetPayment) : (booking.fleetPayment || 0),
      fleetPayStatus: req.body.fleetPayStatus || booking.fleetPayStatus || 'Pending',
      fleetPayMode: req.body.fleetPayMode || booking.fleetPayMode || 'Online',
      fleetPayTxn: req.body.fleetPayTxn || booking.fleetPayTxn || '',
      fleetPaidAt: req.body.fleetPayStatus === 'Paid' && !booking.fleetPaidAt ? new Date().toISOString() : booking.fleetPaidAt,
      fleetPartnerName: req.body.fleetPartnerName || booking.fleetPartnerName || '',
      fleetPartnerEmail: req.body.fleetPartnerEmail || booking.fleetPartnerEmail || '',
      fleetPartnerPhone: req.body.fleetPartnerPhone || booking.fleetPartnerPhone || ''
    };

    await db.update('bookings', { id }, updateData);
    const updatedBooking = { ...booking, ...updateData };

    // Sync to Google Sheet
    syncBooking(updatedBooking, 'complete_journey').catch(err => console.error('Complete booking sheet sync error:', err));

    // Send journey completed email with itemized invoice in real-time
    resolveBookingEmail(updatedBooking).then(resolvedEmail => {
      if (resolvedEmail) updatedBooking.userEmail = resolvedEmail;
      return sendBookingStatusEmail(updatedBooking, 'Completed');
    }).catch(err => console.error('Admin complete booking status email error:', err));

    // If completed by driver, notify admin / driver confirmation
    res.status(200).json({
      success: true,
      message: 'Journey marked as Completed and Invoice generated successfully!',
      booking: updatedBooking,
      invoice: invoiceData
    });
  } catch (error) {
    console.error('Complete booking error:', error);
    res.status(500).json({ success: false, message: 'Server error completing booking.' });
  }
};

// @desc    Admin set/update driver payout & status
// @route   PUT /api/bookings/:id/driver-payout
// @access  Private/Admin
exports.adminSetDriverPayout = async (req, res) => {
  try {
    const { id } = req.params;
    const {
      driverPayment,
      driverBasePayment,
      driverExtraKmRate,
      driverExtraKmPayment,
      extraKms,
      driverPayStatus,
      driverPayMode,
      driverPayTxn,
      driverNotes
    } = req.body;

    const booking = await db.findOne('bookings', { id });
    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found.' });
    }

    const updateFields = {
      driverPayoutUpdatedAt: new Date().toISOString()
    };

    if (driverBasePayment !== undefined) updateFields.driverBasePayment = Number(driverBasePayment);
    if (driverExtraKmRate !== undefined) updateFields.driverExtraKmRate = Number(driverExtraKmRate);
    if (extraKms !== undefined) updateFields.extraKms = Number(extraKms);
    if (driverNotes !== undefined) updateFields.driverNotes = driverNotes;

    const rate = updateFields.driverExtraKmRate !== undefined ? updateFields.driverExtraKmRate : Number(booking.driverExtraKmRate || 15);
    const currentExtraKms = updateFields.extraKms !== undefined ? updateFields.extraKms : Number(booking.extraKms || 0);
    const calculatedExtraPay = currentExtraKms * rate;
    updateFields.driverExtraKmPayment = (driverExtraKmPayment !== undefined) ? Number(driverExtraKmPayment) : calculatedExtraPay;

    if (driverPayment !== undefined) {
      updateFields.driverPayment = Number(driverPayment);
    } else {
      const base = updateFields.driverBasePayment !== undefined ? updateFields.driverBasePayment : Number(booking.driverBasePayment || booking.driverPayment || 0);
      updateFields.driverPayment = base + updateFields.driverExtraKmPayment;
    }

    if (driverPayStatus !== undefined) {
      updateFields.driverPayStatus = driverPayStatus;
      if (driverPayStatus === 'Paid' && !booking.driverPaidAt) {
        updateFields.driverPaidAt = new Date().toISOString();
      }
    }
    if (driverPayMode !== undefined) updateFields.driverPayMode = driverPayMode;
    if (driverPayTxn !== undefined) updateFields.driverPayTxn = driverPayTxn;

    await db.update('bookings', { id }, updateFields);

    // Notify Driver if payout updated or marked paid
    try {
      if (booking.driverId) {
        const ref = (id || '').toUpperCase().substring(0, 8);
        const isPaid = (updateFields.driverPayStatus === 'Paid');
        const payoutAmt = (updateFields.driverPayment !== undefined) ? updateFields.driverPayment : booking.driverPayment;
        createNotification({
          userId: booking.driverId,
          forRole: 'driver',
          title: isPaid ? `Driver Payout Released! 💰 #${ref}` : `Driver Payout Updated #${ref}`,
          message: isPaid
            ? `Your payout of ₹${Number(payoutAmt || 0).toLocaleString('en-IN')} has been released via ${updateFields.driverPayMode || booking.driverPayMode || 'Online'}.`
            : `Your driver payout for trip #${ref} is updated to ₹${Number(payoutAmt || 0).toLocaleString('en-IN')}.`,
          type: 'payment',
          link: 'driver-dashboard.html'
        }).catch(() => { });
      }
    } catch (e) { }

    res.status(200).json({ success: true, message: 'Driver payout updated successfully.', booking: { ...booking, ...updateFields } });
  } catch (error) {
    console.error('Update driver payout error:', error);
    res.status(500).json({ success: false, message: 'Server error updating driver payout.' });
  }
};

// @desc    Admin set/update fleet partner payout & status
// @route   PUT /api/bookings/:id/fleet-payout
// @access  Private/Admin
exports.adminSetFleetPayout = async (req, res) => {
  try {
    const { id } = req.params;
    const {
      fleetPayment,
      fleetPayStatus,
      fleetPayMode,
      fleetPartnerName,
      fleetPartnerEmail,
      fleetPartnerPhone,
      fleetPayTxn,
      fleetNotes
    } = req.body;

    const booking = await db.findOne('bookings', { id });
    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found.' });
    }

    const updateFields = {
      fleetPayoutUpdatedAt: new Date().toISOString()
    };

    if (fleetPayment !== undefined) updateFields.fleetPayment = Number(fleetPayment);
    if (fleetPayStatus !== undefined) {
      updateFields.fleetPayStatus = fleetPayStatus;
      if (fleetPayStatus === 'Paid' && !booking.fleetPaidAt) {
        updateFields.fleetPaidAt = new Date().toISOString();
      }
    }
    if (fleetPayMode !== undefined) updateFields.fleetPayMode = fleetPayMode;
    if (fleetPartnerName !== undefined) updateFields.fleetPartnerName = fleetPartnerName;
    if (fleetPartnerEmail !== undefined) updateFields.fleetPartnerEmail = fleetPartnerEmail;
    if (fleetPartnerPhone !== undefined) updateFields.fleetPartnerPhone = fleetPartnerPhone;
    if (fleetPayTxn !== undefined) updateFields.fleetPayTxn = fleetPayTxn;
    if (fleetNotes !== undefined) updateFields.fleetNotes = fleetNotes;

    await db.update('bookings', { id }, updateFields);
    res.status(200).json({ success: true, message: 'Fleet partner payout updated successfully.', booking: { ...booking, ...updateFields } });
  } catch (error) {
    console.error('Update fleet payout error:', error);
    res.status(500).json({ success: false, message: 'Server error updating fleet partner payout.' });
  }
};

// @desc    Get Booking Invoice Details
// @route   GET /api/bookings/:id/invoice
// @access  Public / Private (Booking owner, assigned driver, admin, or valid bookingId)
exports.getBookingInvoice = async (req, res) => {
  try {
    let { id } = req.params;
    let booking = null;

    if (!id || id === 'latest' || id === 'undefined') {
      if (req.user) {
        const userBookings = await db.find('bookings', { userId: req.user.id, status: 'Completed' });
        if (userBookings.length > 0) {
          userBookings.sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
          booking = userBookings[0];
        }
      }
      if (!booking) {
        const allCompleted = await db.find('bookings', { status: 'Completed' });
        if (allCompleted.length > 0) {
          allCompleted.sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
          booking = allCompleted[0];
        }
      }
    } else {
      booking = await db.findOne('bookings', { id });
    }

    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found.' });
    }

    // Permission check if user is authenticated
    if (req.user) {
      if (req.user.role === 'user' && booking.userId !== req.user.id && booking.userId !== 'guest') {
        return res.status(403).json({ success: false, message: 'Unauthorized to view this invoice.' });
      }
      if (req.user.role === 'driver' && booking.driverId !== req.user.id) {
        return res.status(403).json({ success: false, message: 'Unauthorized to view this trip invoice.' });
      }
    }

    // Invoices are only available after completion of the journey
    if (booking.status !== 'Completed' || !booking.invoice) {
      return res.status(400).json({
        success: false,
        message: 'The invoice will be generated and available for download once your journey is completed.'
      });
    }

    let invoice = booking.invoice;
    // Ensure gst is 0 even if older cached invoice
    invoice.gstRate = 0;
    invoice.cgst = 0;
    invoice.sgst = 0;
    invoice.gstAmount = 0;
    invoice.totalAmount = invoice.subtotal || invoice.totalAmount;

    // Fetch user details for richer invoice if available
    let customerUser = null;
    if (booking.userId && booking.userId !== 'guest') {
      const u = await db.findOne('users', { id: booking.userId });
      if (u) {
        customerUser = {
          name: u.name,
          email: u.email,
          phone: u.phone
        };
      }
    }

    const companyDetails = {
      name: 'RhinoVoyage',
      tagline: 'Premier Assam & Northeast Travel Experience',
      address: 'LKB Road, Amulapatty, Sivasagar, Assam — 785640, India',
      phone: '+91 98648 20229, +91 99542 53585',
      email: 'info@rhinovoyage.com',
      website: 'www.rhinovoyage.com'
    };

    res.status(200).json({
      success: true,
      booking,
      invoice,
      customerUser,
      company: companyDetails
    });
  } catch (error) {
    console.error('Get booking invoice error:', error);
    res.status(500).json({ success: false, message: 'Server error retrieving invoice.' });
  }
};

// @desc    Delete Booking
// @route   DELETE /api/bookings/:id
// @access  Private/Admin
exports.deleteBooking = async (req, res) => {
  try {
    const { id } = req.params;

    const exists = await db.findOne('bookings', { id });
    if (!exists) {
      return res.status(404).json({ success: false, message: 'Booking not found.' });
    }

    // Sync booking deletion to Google Sheet
    syncBooking(exists, 'delete').catch(err => console.error('Booking delete sheet sync error:', err));

    await db.delete('bookings', { id });

    res.status(200).json({ success: true, message: 'Booking deleted successfully.' });
  } catch (error) {
    console.error('Delete booking error:', error);
    res.status(500).json({ success: false, message: 'Server error deleting booking.' });
  }
};

// @desc    Assign Driver to Booking
// @route   PUT /api/bookings/:id/assign-driver
// @access  Private/Admin
exports.assignDriver = async (req, res) => {
  try {
    const { id } = req.params;
    const { driverId } = req.body;

    const booking = await db.findOne('bookings', { id });
    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found.' });
    }

    let driverName = '';
    if (driverId) {
      const driver = await db.findOne('users', { id: driverId, role: 'driver' });
      if (!driver) {
        return res.status(404).json({ success: false, message: 'Driver not found.' });
      }
      if (driver.verificationStatus !== 'Approved') {
        return res.status(400).json({ success: false, message: 'Cannot assign an unverified or rejected driver.' });
      }
      driverName = driver.name;
    }

    // Update booking in DB
    await db.update('bookings', { id }, { driverId: driverId || '', driverName });

    const updatedBooking = { ...booking, driverId: driverId || '', driverName };

    // Sync booking status/assignment update to Google Sheet
    syncBooking(updatedBooking, 'assign_driver').catch(err => console.error('Booking driver update sheet sync error:', err));

    // Notify Driver of new assignment
    try {
      if (driverId) {
        const ref = (id || '').toUpperCase().substring(0, 8);
        createNotification({
          userId: driverId,
          forRole: 'driver',
          title: `New Dispatch Assigned! 🚗 #${ref}`,
          message: `You are assigned to drive ${booking.pickupLocation || 'Pickup'} to ${booking.dropLocation || 'Destination'} on ${booking.pickupDate}. Tap to accept.`,
          type: 'driver',
          link: 'driver-dashboard.html'
        }).catch(() => { });

        // Dispatch transactional email to driver
        const assignedDriver = await db.findOne('users', { id: driverId });
        if (assignedDriver && assignedDriver.email) {
          sendDriverTripDispatchEmail(assignedDriver, updatedBooking).catch(err => console.error('Driver dispatch email error:', err));
        }

        // Notify customer via email that chauffeur has been assigned
        resolveBookingEmail(updatedBooking).then(em => {
          if (em) updatedBooking.userEmail = em;
          return sendCustomerDriverAssignedEmail(updatedBooking, assignedDriver);
        }).catch(err => console.error('Customer driver assigned email error:', err));
      }
    } catch (e) { }

    res.status(200).json({
      success: true,
      message: driverId ? `Driver ${driverName} successfully assigned.` : 'Driver unassigned successfully.',
      booking: updatedBooking
    });
  } catch (error) {
    console.error('Assign driver error:', error);
    res.status(500).json({ success: false, message: 'Server error assigning driver.' });
  }
};

// @desc    Assign Car to Booking
// @route   PUT /api/bookings/:id/assign-car
// @access  Private/Admin
exports.assignCar = async (req, res) => {
  try {
    const { id } = req.params;
    const { carId } = req.body;

    const booking = await db.findOne('bookings', { id });
    if (!booking) {
      return res.status(404).json({ success: false, message: 'Booking not found.' });
    }

    let carModel = '';
    let carNumber = '';
    let fleetPartnerName = booking.fleetPartnerName || '';
    let fleetPartnerEmail = booking.fleetPartnerEmail || '';
    let fleetPartnerPhone = booking.fleetPartnerPhone || '';

    if (carId) {
      const car = await db.findOne('cars', { id: carId });
      if (!car) {
        return res.status(404).json({ success: false, message: 'Car not found.' });
      }
      if (car.status && car.status.toLowerCase() !== 'approved') {
        return res.status(400).json({
          success: false,
          message: `Vehicle ${car.plateNumber} is not approved by Admin yet (Status: ${car.status}). Only approved fleet vehicles can be assigned to trips.`
        });
      }
      carModel = car.modelName;
      carNumber = car.plateNumber;
      if (car.owner) fleetPartnerName = car.owner;
      if (car.ownerEmail) fleetPartnerEmail = car.ownerEmail;
      if (car.ownerPhone) fleetPartnerPhone = car.ownerPhone;
    }

    const updateFields = {
      carId: carId || '',
      carModel,
      carNumber,
      fleetPartnerName,
      fleetPartnerEmail,
      fleetPartnerPhone
    };
    if (!booking.fleetPayStatus) updateFields.fleetPayStatus = 'Pending';
    if (!booking.fleetPayMode) updateFields.fleetPayMode = 'Online';

    // Update booking in DB
    await db.update('bookings', { id }, updateFields);

    const updatedBooking = { ...booking, ...updateFields };

    // Sync booking status/assignment update to Google Sheet
    syncBooking(updatedBooking, 'assign_car').catch(err => console.error('Booking car update sheet sync error:', err));

    res.status(200).json({
      success: true,
      message: carId ? `Car ${carModel} (${carNumber}) successfully assigned.` : 'Car unassigned successfully.',
      booking: updatedBooking
    });
  } catch (error) {
    console.error('Assign car error:', error);
    res.status(500).json({ success: false, message: 'Server error assigning car.' });
  }
};

// @desc    Trigger comprehensive database sync to Google Sheets
// @route   POST /api/bookings/sync-sheets
// @access  Private (Admin)
exports.syncSheetsToGoogle = async (req, res) => {
  try {
    const { syncAllDataToSheet } = require('../utils/sheets');
    const result = await syncAllDataToSheet();
    if (result.success) {
      res.status(200).json({
        success: true,
        message: 'Google Sheets synchronization completed successfully across all sections.',
        counts: result.count
      });
    } else {
      res.status(500).json({
        success: false,
        message: 'Google Sheets synchronization encountered an issue: ' + (result.error || 'Unknown error')
      });
    }
  } catch (error) {
    console.error('Sync sheets controller error:', error);
    res.status(500).json({ success: false, message: 'Server error during Google Sheets synchronization.' });
  }
};
