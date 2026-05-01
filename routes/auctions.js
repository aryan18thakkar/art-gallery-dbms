// routes/auctions.js
const router = require('express').Router();
const c = require('../controllers/auctionController');

router.get('/active',        c.getActiveAuctions);
router.get('/results',       c.getAuctionResults);
router.get('/',              c.getAllAuctions);
router.get('/:id',           c.getAuctionById);
router.get('/:id/items',     c.getAuctionItems);
router.post('/',             c.createAuction);
router.post('/:id/close',    c.closeAuction);
router.post('/:id/items',    c.addAuctionItem);

module.exports = router;
