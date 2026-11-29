const db = require('../config/db');

// Helper to format currency in Indian Rupees format
function formatINR(amount) {
  const num = Math.round(Number(amount) || 0);
  return `₹${num.toLocaleString('en-IN')}`;
}

// Helper to parse numbers from price strings like "₹16,500" or 16500
function parsePrice(priceVal) {
  if (typeof priceVal === 'number') return priceVal;
  if (!priceVal) return 0;
  const cleaned = String(priceVal).replace(/[^0-9]/g, '');
  return parseInt(cleaned, 10) || 0;
}

// ============================================================================
// 1. TOUR PACKAGES / TRIPS
// ============================================================================

/**
 * @desc Get all tour packages
 * @route GET /api/catalog/packages
 * @access Public
 */
exports.getPackages = async (req, res) => {
  try {
    res.set({
      'Cache-Control': 'no-store, no-cache, must-revalidate, proxy-revalidate',
      'Pragma': 'no-cache',
      'Expires': '0',
      'Surrogate-Control': 'no-store'
    });
    const { status, region, search } = req.query;
    let packages = await db.find('packages');

    // Filter by status if requested
    if (status && status !== 'all') {
      packages = packages.filter(p => (p.status || 'Available').toLowerCase() === status.toLowerCase());
    }

    // Filter by region
    if (region && region !== 'all') {
      packages = packages.filter(p => (p.region || '').toLowerCase() === region.toLowerCase());
    }

    // Search query
    if (search) {
      const q = search.toLowerCase();
      packages = packages.filter(p => 
        (p.title && p.title.toLowerCase().includes(q)) ||
        (p.key && p.key.toLowerCase().includes(q)) ||
        (p.region && p.region.toLowerCase().includes(q)) ||
        (p.vehicle && p.vehicle.toLowerCase().includes(q))
      );
    }

    res.status(200).json({
      success: true,
      count: packages.length,
      data: packages
    });
  } catch (error) {
    console.error('Error fetching packages:', error);
    res.status(500).json({ success: false, message: 'Server error fetching tour packages.' });
  }
};

/**
 * @desc Get single tour package by ID or Key
 * @route GET /api/catalog/packages/:id
 * @access Public
 */
exports.getPackageById = async (req, res) => {
  try {
    res.set({
      'Cache-Control': 'no-store, no-cache, must-revalidate, proxy-revalidate',
      'Pragma': 'no-cache',
      'Expires': '0',
      'Surrogate-Control': 'no-store'
    });
    const { id } = req.params;
    let pkg = await db.findOne('packages', { id });
    if (!pkg) {
      pkg = await db.findOne('packages', { key: id });
    }

    if (!pkg) {
      return res.status(404).json({ success: false, message: 'Tour package not found.' });
    }

    res.status(200).json({ success: true, data: pkg });
  } catch (error) {
    console.error('Error fetching package details:', error);
    res.status(500).json({ success: false, message: 'Server error fetching package details.' });
  }
};

/**
 * @desc Create a new tour package
 * @route POST /api/catalog/packages
 * @access Admin
 */
exports.createPackage = async (req, res) => {
  try {
    const { title, key, duration, price, vehicle, region, badge, includes, days, status, class: pkgClass } = req.body;

    if (!title) {
      return res.status(400).json({ success: false, message: 'Package title is required.' });
    }

    const packageKey = key || title.trim();
    const existing = await db.findOne('packages', { key: packageKey });
    if (existing) {
      return res.status(400).json({ success: false, message: `A package with key "${packageKey}" already exists.` });
    }

    const rawPrice = parsePrice(price);
    const formattedPrice = (typeof price === 'string' && price.startsWith('₹')) ? price : formatINR(rawPrice);

    const newPackage = {
      id: `pkg_${packageKey.toLowerCase().replace(/[^a-z0-9]/g, '_')}_${Date.now().toString(36)}`,
      key: packageKey,
      title: title.trim(),
      duration: duration || '3 Days / 2 Nights',
      price: formattedPrice,
      rawPrice,
      vehicle: vehicle || 'SUV / Ertiga',
      region: region || 'Assam',
      badge: badge || 'Popular',
      class: pkgClass || 'pkg-v1',
      includes: Array.isArray(includes) ? includes : (includes ? includes.split(',').map(s => s.trim()) : []),
      days: Array.isArray(days) ? days : [],
      status: status || 'Available',
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    };

    await db.insert('packages', newPackage);

    res.status(201).json({
      success: true,
      message: 'New tour package created successfully! 🎉',
      data: newPackage
    });
  } catch (error) {
    console.error('Error creating package:', error);
    res.status(500).json({ success: false, message: 'Failed to create tour package.' });
  }
};

/**
 * @desc Update a tour package
 * @route PUT /api/catalog/packages/:id
 * @access Admin
 */
exports.updatePackage = async (req, res) => {
  try {
    const { id } = req.params;
    let pkg = await db.findOne('packages', { id });
    if (!pkg) {
      pkg = await db.findOne('packages', { key: id });
    }

    if (!pkg) {
      return res.status(404).json({ success: false, message: 'Tour package not found.' });
    }

    const updateData = { updatedAt: new Date().toISOString() };

    if (req.body.title !== undefined) updateData.title = req.body.title.trim();
    if (req.body.key !== undefined) updateData.key = req.body.key.trim();
    if (req.body.duration !== undefined) updateData.duration = req.body.duration.trim();
    if (req.body.vehicle !== undefined) updateData.vehicle = req.body.vehicle.trim();
    if (req.body.region !== undefined) updateData.region = req.body.region.trim();
    if (req.body.badge !== undefined) updateData.badge = req.body.badge.trim();
    if (req.body.status !== undefined) updateData.status = req.body.status; // 'Available' or 'Not Available'
    if (req.body.class !== undefined) updateData.class = req.body.class;

    if (req.body.price !== undefined) {
      const raw = parsePrice(req.body.price);
      updateData.rawPrice = raw;
      updateData.price = (typeof req.body.price === 'string' && req.body.price.startsWith('₹')) 
        ? req.body.price 
        : formatINR(raw);
    }

    if (req.body.includes !== undefined) {
      updateData.includes = Array.isArray(req.body.includes) 
        ? req.body.includes 
        : req.body.includes.split(',').map(s => s.trim()).filter(Boolean);
    }

    if (req.body.days !== undefined && Array.isArray(req.body.days)) {
      updateData.days = req.body.days;
    }

    await db.update('packages', { id: pkg.id }, updateData);

    const updated = { ...pkg, ...updateData };
    res.status(200).json({
      success: true,
      message: `Package "${updated.title}" updated successfully!`,
      data: updated
    });
  } catch (error) {
    console.error('Error updating package:', error);
    res.status(500).json({ success: false, message: 'Failed to update tour package.' });
  }
};

/**
 * @desc Quick increase or decrease tour package price
 * @route PATCH /api/catalog/packages/:id/price
 * @access Admin
 */
exports.adjustPackagePrice = async (req, res) => {
  try {
    const { id } = req.params;
    const { change, exactPrice } = req.body;

    let pkg = await db.findOne('packages', { id });
    if (!pkg) pkg = await db.findOne('packages', { key: id });

    if (!pkg) {
      return res.status(404).json({ success: false, message: 'Tour package not found.' });
    }

    let currentPrice = pkg.rawPrice || parsePrice(pkg.price);
    let newPrice = currentPrice;

    if (exactPrice !== undefined) {
      newPrice = Math.max(0, parsePrice(exactPrice));
    } else if (change !== undefined) {
      newPrice = Math.max(0, currentPrice + Number(change));
    }

    const priceString = formatINR(newPrice);
    const updateData = {
      rawPrice: newPrice,
      price: priceString,
      updatedAt: new Date().toISOString()
    };

    await db.update('packages', { id: pkg.id }, updateData);

    res.status(200).json({
      success: true,
      message: `Price for "${pkg.title}" updated to ${priceString}`,
      data: { ...pkg, ...updateData }
    });
  } catch (error) {
    console.error('Error adjusting package price:', error);
    res.status(500).json({ success: false, message: 'Failed to adjust price.' });
  }
};

/**
 * @desc Quick toggle availability status (Available <-> Not Available)
 * @route PATCH /api/catalog/packages/:id/toggle
 * @access Admin
 */
exports.togglePackageStatus = async (req, res) => {
  try {
    const { id } = req.params;
    let pkg = await db.findOne('packages', { id });
    if (!pkg) pkg = await db.findOne('packages', { key: id });

    if (!pkg) {
      return res.status(404).json({ success: false, message: 'Tour package not found.' });
    }

    const currentStatus = pkg.status || 'Available';
    const newStatus = (currentStatus === 'Available') ? 'Not Available' : 'Available';

    await db.update('packages', { id: pkg.id }, { 
      status: newStatus,
      updatedAt: new Date().toISOString()
    });

    res.status(200).json({
      success: true,
      message: `Package "${pkg.title}" marked as ${newStatus}!`,
      status: newStatus
    });
  } catch (error) {
    console.error('Error toggling package status:', error);
    res.status(500).json({ success: false, message: 'Failed to toggle package status.' });
  }
};

/**
 * @desc Delete a tour package
 * @route DELETE /api/catalog/packages/:id
 * @access Admin
 */
exports.deletePackage = async (req, res) => {
  try {
    const { id } = req.params;
    let pkg = await db.findOne('packages', { id });
    if (!pkg) pkg = await db.findOne('packages', { key: id });

    if (!pkg) {
      return res.status(404).json({ success: false, message: 'Tour package not found.' });
    }

    await db.delete('packages', { id: pkg.id });

    res.status(200).json({
      success: true,
      message: `Tour package "${pkg.title}" has been deleted.`
    });
  } catch (error) {
    console.error('Error deleting package:', error);
    res.status(500).json({ success: false, message: 'Failed to delete tour package.' });
  }
};

// ============================================================================
// 2. FLEET / CAR RENTAL CATEGORIES & AVAILABILITY
// ============================================================================

/**
 * @desc Get all fleet categories
 * @route GET /api/catalog/fleet
 * @access Public
 */
exports.getFleetCategories = async (req, res) => {
  try {
    res.set({
      'Cache-Control': 'no-store, no-cache, must-revalidate, proxy-revalidate',
      'Pragma': 'no-cache',
      'Expires': '0',
      'Surrogate-Control': 'no-store'
    });
    const categories = await db.find('fleet_categories');
    res.status(200).json({
      success: true,
      count: categories.length,
      data: categories
    });
  } catch (error) {
    console.error('Error fetching fleet categories:', error);
    res.status(500).json({ success: false, message: 'Server error fetching fleet categories.' });
  }
};

/**
 * @desc Update a fleet category (e.g. Luxury, Sedan, SUV, Bus)
 * @route PUT /api/catalog/fleet/:id
 * @access Admin
 */
exports.updateFleetCategory = async (req, res) => {
  try {
    const { id } = req.params;
    let cat = await db.findOne('fleet_categories', { id });
    if (!cat) cat = await db.findOne('fleet_categories', { key: id });

    if (!cat) {
      return res.status(404).json({ success: false, message: 'Fleet category not found.' });
    }

    const updateData = { updatedAt: new Date().toISOString() };

    if (req.body.name !== undefined) updateData.name = req.body.name.trim();
    if (req.body.displayName !== undefined) updateData.displayName = req.body.displayName.trim();
    if (req.body.subtitle !== undefined) updateData.subtitle = req.body.subtitle.trim();
    if (req.body.seats !== undefined) updateData.seats = req.body.seats.trim();
    if (req.body.status !== undefined) updateData.status = req.body.status; // 'Available' or 'Not Available'
    if (req.body.image !== undefined) updateData.image = req.body.image;

    if (req.body.basePrice !== undefined) {
      const bp = parsePrice(req.body.basePrice);
      updateData.basePrice = bp;
      updateData.priceDisplay = req.body.priceDisplay || `Starting ${formatINR(bp)}/day`;
    } else if (req.body.priceDisplay !== undefined) {
      updateData.priceDisplay = req.body.priceDisplay.trim();
    }

    if (req.body.features !== undefined) {
      updateData.features = Array.isArray(req.body.features)
        ? req.body.features
        : req.body.features.split(',').map(s => s.trim()).filter(Boolean);
    }

    await db.update('fleet_categories', { id: cat.id }, updateData);

    const updated = { ...cat, ...updateData };
    res.status(200).json({
      success: true,
      message: `Fleet category "${updated.displayName}" updated successfully!`,
      data: updated
    });
  } catch (error) {
    console.error('Error updating fleet category:', error);
    res.status(500).json({ success: false, message: 'Failed to update fleet category.' });
  }
};

/**
 * @desc Quick toggle vehicle availability (e.g. if Luxury is out of stock / not available)
 * @route PATCH /api/catalog/fleet/:id/toggle
 * @access Admin
 */
exports.toggleFleetCategoryStatus = async (req, res) => {
  try {
    const { id } = req.params;
    let cat = await db.findOne('fleet_categories', { id });
    if (!cat) cat = await db.findOne('fleet_categories', { key: id });

    if (!cat) {
      return res.status(404).json({ success: false, message: 'Fleet category not found.' });
    }

    const currentStatus = cat.status || 'Available';
    const newStatus = (currentStatus === 'Available') ? 'Not Available' : 'Available';

    await db.update('fleet_categories', { id: cat.id }, {
      status: newStatus,
      updatedAt: new Date().toISOString()
    });

    res.status(200).json({
      success: true,
      message: `Vehicle "${cat.displayName}" is now marked as ${newStatus}!`,
      status: newStatus,
      category: cat.displayName
    });
  } catch (error) {
    console.error('Error toggling vehicle status:', error);
    res.status(500).json({ success: false, message: 'Failed to toggle vehicle availability.' });
  }
};

/**
 * @desc Quick adjust fleet base rental price
 * @route PATCH /api/catalog/fleet/:id/price
 * @access Admin
 */
exports.adjustFleetPrice = async (req, res) => {
  try {
    const { id } = req.params;
    const { change, exactPrice } = req.body;

    let cat = await db.findOne('fleet_categories', { id });
    if (!cat) cat = await db.findOne('fleet_categories', { key: id });

    if (!cat) {
      return res.status(404).json({ success: false, message: 'Fleet category not found.' });
    }

    let currentPrice = cat.basePrice || parsePrice(cat.priceDisplay);
    let newPrice = currentPrice;

    if (exactPrice !== undefined) {
      newPrice = Math.max(0, parsePrice(exactPrice));
    } else if (change !== undefined) {
      newPrice = Math.max(0, currentPrice + Number(change));
    }

    const priceDisplay = `Starting ${formatINR(newPrice)}/day`;
    const updateData = {
      basePrice: newPrice,
      priceDisplay,
      updatedAt: new Date().toISOString()
    };

    await db.update('fleet_categories', { id: cat.id }, updateData);

    res.status(200).json({
      success: true,
      message: `Rental rate for "${cat.displayName}" updated to ${priceDisplay}`,
      data: { ...cat, ...updateData }
    });
  } catch (error) {
    console.error('Error adjusting fleet price:', error);
    res.status(500).json({ success: false, message: 'Failed to adjust vehicle price.' });
  }
};

/**
 * @desc Create custom fleet category
 * @route POST /api/catalog/fleet
 * @access Admin
 */
exports.createFleetCategory = async (req, res) => {
  try {
    const { key, name, displayName, subtitle, basePrice, priceDisplay, image, seats, features, status } = req.body;

    if (!displayName) {
      return res.status(400).json({ success: false, message: 'Vehicle category display name is required.' });
    }

    const catKey = key || displayName.trim();
    const existing = await db.findOne('fleet_categories', { key: catKey });
    if (existing) {
      return res.status(400).json({ success: false, message: `A category with key "${catKey}" already exists.` });
    }

    const bp = parsePrice(basePrice);
    const newCat = {
      id: `fleet_${catKey.toLowerCase().replace(/[^a-z0-9]/g, '_')}_${Date.now().toString(36)}`,
      key: catKey,
      name: name || `${displayName} Rental`,
      displayName: displayName.trim().toUpperCase(),
      subtitle: subtitle || 'Premium fleet vehicle',
      basePrice: bp,
      priceDisplay: priceDisplay || `Starting ${formatINR(bp)}/day`,
      image: image || './luxury.png',
      seats: seats || '4-7 Seats',
      status: status || 'Available',
      features: Array.isArray(features) ? features : (features ? features.split(',').map(s => s.trim()) : []),
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    };

    await db.insert('fleet_categories', newCat);

    res.status(201).json({
      success: true,
      message: `New vehicle category "${newCat.displayName}" added to fleet! 🚗`,
      data: newCat
    });
  } catch (error) {
    console.error('Error creating fleet category:', error);
    res.status(500).json({ success: false, message: 'Failed to create fleet category.' });
  }
};

/**
 * @desc Delete custom fleet category
 * @route DELETE /api/catalog/fleet/:id
 * @access Admin
 */
exports.deleteFleetCategory = async (req, res) => {
  try {
    const { id } = req.params;
    let cat = await db.findOne('fleet_categories', { id });
    if (!cat) cat = await db.findOne('fleet_categories', { key: id });

    if (!cat) {
      return res.status(404).json({ success: false, message: 'Fleet category not found.' });
    }

    await db.delete('fleet_categories', { id: cat.id });

    res.status(200).json({
      success: true,
      message: `Vehicle category "${cat.displayName}" deleted.`
    });
  } catch (error) {
    console.error('Error deleting fleet category:', error);
    res.status(500).json({ success: false, message: 'Failed to delete vehicle category.' });
  }
};

