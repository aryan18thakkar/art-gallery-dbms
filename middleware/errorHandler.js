// middleware/errorHandler.js

function errorHandler(err, req, res, next) {
  console.error('[ERROR]', err.message);

  // Oracle-specific error codes
  if (err.errorNum) {
    switch (err.errorNum) {
      case 1:    return res.status(409).json({ error: 'Duplicate value — record already exists.' });
      case 2291: return res.status(400).json({ error: 'Foreign key violation — referenced record does not exist.' });
      case 2292: return res.status(400).json({ error: 'Cannot delete — child records exist.' });
      case 1400: return res.status(400).json({ error: 'NOT NULL constraint violated.' });
      case 2290: return res.status(400).json({ error: 'Check constraint violated.' });
      default:   return res.status(500).json({ error: `Oracle error ${err.errorNum}: ${err.message}` });
    }
  }

  const status = err.status || 500;
  res.status(status).json({ error: err.message || 'Internal server error' });
}

function notFound(req, res) {
  res.status(404).json({ error: `Route ${req.method} ${req.path} not found` });
}

module.exports = { errorHandler, notFound };
