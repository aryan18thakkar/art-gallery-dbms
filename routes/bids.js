// routes/bids.js
const router = require('express').Router();
const c = require('../controllers/bidController');

router.get('/item/:auction_item_id',          c.getBidsByItem);
router.get('/item/:auction_item_id/highest',  c.getHighestBid);
router.get('/buyer/:buyer_id',                c.getBidsByBuyer);
router.post('/',                              c.placeBid);

module.exports = router;
