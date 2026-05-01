// controllers/bidController.js
const db = require('../db/connection');

// GET /api/bids/item/:auction_item_id
const getBidsByItem = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT b.bid_id, b.bid_amount, b.bid_time,
              bu.buyer_id, bu.name AS buyer_name, bu.email
       FROM   bid    b
       JOIN   buyer  bu ON bu.buyer_id = b.buyer_id
       WHERE  b.auction_item_id = :id
       ORDER BY b.bid_amount DESC`,
      [req.params.auction_item_id]
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

// GET /api/bids/item/:auction_item_id/highest
const getHighestBid = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT fn_get_highest_bid(:id) AS highest_bid FROM dual`,
      [req.params.auction_item_id]
    );
    res.json(result.rows[0]);
  } catch (err) { next(err); }
};

// GET /api/bids/buyer/:buyer_id
const getBidsByBuyer = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT b.bid_id, b.bid_amount, b.bid_time,
              ai.auction_item_id, aw.title AS artwork_title,
              a.auction_id, a.status AS auction_status
       FROM   bid           b
       JOIN   auction_item  ai ON ai.auction_item_id = b.auction_item_id
       JOIN   artwork        aw ON aw.artwork_id      = ai.artwork_id
       JOIN   auction        a  ON a.auction_id       = ai.auction_id
       WHERE  b.buyer_id = :id
       ORDER BY b.bid_time DESC`,
      [req.params.buyer_id]
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

// POST /api/bids  — calls proc_place_bid
const placeBid = async (req, res, next) => {
  const { auction_item_id, buyer_id, bid_amount } = req.body;
  if (!auction_item_id || !buyer_id || !bid_amount)
    return res.status(400).json({ error: 'auction_item_id, buyer_id and bid_amount are required' });
  try {
    await db.callProcedure(
      `BEGIN proc_place_bid(:auction_item_id, :buyer_id, :bid_amount); END;`,
      { auction_item_id, buyer_id, bid_amount }
    );
    res.status(201).json({ message: `Bid of ${bid_amount} placed successfully` });
  } catch (err) { next(err); }
};

module.exports = { getBidsByItem, getHighestBid, getBidsByBuyer, placeBid };
