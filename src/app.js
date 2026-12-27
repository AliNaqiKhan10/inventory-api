const express = require('express');
const { calculateRemaining } = require('./stock');

const app = express();
app.use(express.json());

app.get('/health', (req, res) => {
  res.json({ status: 'ok', message: 'Inventory API is running' });
});

app.post('/stock', (req, res) => {
  const { quantity, sold } = req.body || {};
  try {
    res.json({ quantity, sold, remaining: calculateRemaining(quantity, sold) });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

// Malformed JSON bodies also return a JSON 400 instead of an HTML error page.
app.use((err, req, res, next) => {
  if (err.type === 'entity.parse.failed') {
    return res.status(400).json({ error: 'request body must be valid JSON' });
  }
  return next(err);
});

module.exports = app;
