// routes/payments.js
const router = require('express').Router();
const c = require('../controllers/paymentController');

router.get('/',     c.getAllPayments);
router.get('/:id',  c.getPaymentById);
router.post('/',    c.processPayment);

module.exports = router;
