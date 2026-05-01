// controllers/paymentController.js
const db = require('../db/connection');

// GET /api/payments
const getAllPayments = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT p.payment_id, p.amount, p.payment_date, p.payment_mode,
              b.bid_id, b.bid_amount,
              bu.name AS buyer_name,
              aw.title AS artwork_title
       FROM   payment  p
       JOIN   bid      b  ON b.bid_id    = p.bid_id
       JOIN   buyer    bu ON bu.buyer_id = b.buyer_id
       JOIN   auction_item ai ON ai.auction_item_id = b.auction_item_id
       JOIN   artwork  aw ON aw.artwork_id = ai.artwork_id
       ORDER BY p.payment_date DESC`
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

// GET /api/payments/:id
const getPaymentById = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT p.payment_id, p.amount, p.payment_date, p.payment_mode,
              b.bid_id, b.bid_amount, b.bid_time,
              bu.buyer_id, bu.name AS buyer_name, bu.email,
              aw.title AS artwork_title, ar.name AS artist_name
       FROM   payment  p
       JOIN   bid      b  ON b.bid_id           = p.bid_id
       JOIN   buyer    bu ON bu.buyer_id        = b.buyer_id
       JOIN   auction_item ai ON ai.auction_item_id = b.auction_item_id
       JOIN   artwork  aw ON aw.artwork_id      = ai.artwork_id
       JOIN   artist   ar ON ar.artist_id       = aw.artist_id
       WHERE  p.payment_id = :id`,
      [req.params.id]
    );
    if (!result.rows.length) return res.status(404).json({ error: 'Payment not found' });
    res.json(result.rows[0]);
  } catch (err) { next(err); }
};

// POST /api/payments  — calls proc_process_payment
const processPayment = async (req, res, next) => {
  const { bid_id, amount, payment_mode } = req.body;
  if (!bid_id || !amount || !payment_mode)
    return res.status(400).json({ error: 'bid_id, amount and payment_mode are required' });
  const validModes = ['Cash', 'Card', 'Online', 'Cheque'];
  if (!validModes.includes(payment_mode))
    return res.status(400).json({ error: `payment_mode must be one of: ${validModes.join(', ')}` });
  try {
    await db.callProcedure(
      `BEGIN proc_process_payment(:bid_id, :amount, :payment_mode); END;`,
      { bid_id, amount, payment_mode }
    );
    res.status(201).json({ message: `Payment of ${amount} processed successfully` });
  } catch (err) { next(err); }
};

module.exports = { getAllPayments, getPaymentById, processPayment };
