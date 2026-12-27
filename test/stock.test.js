const test = require('node:test');
const assert = require('node:assert/strict');
const { calculateRemaining } = require('../src/stock');

test('valid case: returns quantity minus sold', () => {
  assert.equal(calculateRemaining(100, 30), 70);
});

test('invalid case: rejects sold greater than quantity', () => {
  assert.throws(() => calculateRemaining(10, 20), RangeError);
});
