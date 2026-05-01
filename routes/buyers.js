// routes/buyers.js
const router = require('express').Router();
const c = require('../controllers/buyerController');

router.get('/',                   c.getAllBuyers);
router.get('/:id',                c.getBuyerById);
router.get('/:id/purchases',      c.getBuyerPurchases);
router.get('/:id/total-spent',    c.getBuyerTotal);
router.post('/',                  c.createBuyer);
router.put('/:id',                c.updateBuyer);
router.delete('/:id',             c.deleteBuyer);

module.exports = router;
