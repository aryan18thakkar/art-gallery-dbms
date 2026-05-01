// routes/analytics.js
const router = require('express').Router();
const c = require('../controllers/analyticsController');

router.get('/dashboard',       c.getDashboard);
router.get('/top-buyers',      c.getTopBuyers);
router.get('/top-artists',     c.getTopArtists);
router.get('/categories',      c.getCategorySummary);
router.get('/running-revenue', c.getRunningRevenue);
router.get('/bid-rankings',    c.getBidRankings);
router.get('/ownership',       c.getCurrentOwnership);

module.exports = router;
