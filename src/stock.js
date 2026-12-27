function isNonNegativeInteger(value) {
  return Number.isSafeInteger(value) && value >= 0;
}

// Returns the remaining stock, or throws a RangeError/TypeError for bad input.
function calculateRemaining(quantity, sold) {
  if (!isNonNegativeInteger(quantity) || !isNonNegativeInteger(sold)) {
    throw new TypeError('quantity and sold must be non-negative integers');
  }
  if (sold > quantity) {
    throw new RangeError('sold cannot exceed quantity');
  }
  return quantity - sold;
}

module.exports = { calculateRemaining };
