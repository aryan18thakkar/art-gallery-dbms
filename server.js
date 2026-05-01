// server.js  —  Art Gallery & Auction House REST API
require('dotenv').config();
const express = require('express');
const cors    = require('cors');
const morgan  = require('morgan');

const { initPool, closePool } = require('./db/connection');
const { errorHandler, notFound } = require('./middleware/errorHandler');

const app  = express();
const PORT = process.env.PORT || 3000;

// ── Middleware ──────────────────────────────────────────────────────────────
app.use(cors());
app.use(express.json());
app.use(morgan('dev'));

// ── Health check ────────────────────────────────────────────────────────────
app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString(), service: 'Art Gallery API' });
});

// ── API routes ──────────────────────────────────────────────────────────────
app.use('/api/artists',    require('./routes/artists'));
app.use('/api/artworks',   require('./routes/artworks'));
app.use('/api/auctions',   require('./routes/auctions'));
app.use('/api/bids',       require('./routes/bids'));
app.use('/api/buyers',     require('./routes/buyers'));
app.use('/api/payments',   require('./routes/payments'));
app.use('/api/galleries',  require('./routes/galleries'));
app.use('/api/analytics',  require('./routes/analytics'));

// ── Root info ────────────────────────────────────────────────────────────────
app.get('/', (req, res) => {
  res.json({
    name:    'Art Gallery & Auction House API',
    version: '1.0.0',
    endpoints: {
      artists:    '/api/artists',
      artworks:   '/api/artworks',
      auctions:   '/api/auctions',
      bids:       '/api/bids',
      buyers:     '/api/buyers',
      payments:   '/api/payments',
      galleries:  '/api/galleries',
      analytics:  '/api/analytics',
    }
  });
});

// ── 404 & error handlers ─────────────────────────────────────────────────────
app.use(notFound);
app.use(errorHandler);

// ── Boot ─────────────────────────────────────────────────────────────────────
async function start() {
  await initPool();          // connect to Oracle before accepting traffic
  const server = app.listen(PORT, () => {
    console.log(`\n🎨  Art Gallery API running on http://localhost:${PORT}`);
    console.log(`📋  Endpoints: http://localhost:${PORT}/\n`);
  });

  // Graceful shutdown
  ['SIGINT', 'SIGTERM'].forEach(sig => {
    process.on(sig, async () => {
      console.log(`\nReceived ${sig} — shutting down gracefully...`);
      server.close(async () => {
        await closePool();
        console.log('✅  Pool closed. Bye!');
        process.exit(0);
      });
    });
  });
}

start().catch(err => {
  console.error('Fatal startup error:', err.message);
  process.exit(1);
});
