// controllers/auctionController.js
const db = require('../db/connection');

// GET /api/auctions  — ?status=Active|Closed
const getAllAuctions = async (req, res, next) => {
  try {
    const { status } = req.query;
    let sql = `SELECT a.auction_id, a.start_date, a.end_date, a.status,
                      s.name AS auctioneer, s.staff_id,
                      COUNT(ai.auction_item_id) AS total_items
               FROM   auction  a
               JOIN   staff    s  ON s.staff_id    = a.staff_id
               LEFT JOIN auction_item ai ON ai.auction_id = a.auction_id
               WHERE  1=1`;
    const binds = {};
    if (status) { sql += ` AND a.status = :status`; binds.status = status; }
    sql += ` GROUP BY a.auction_id, a.start_date, a.end_date, a.status, s.name, s.staff_id
             ORDER BY a.start_date DESC`;
    const result = await db.execute(sql, binds);
    res.json(result.rows);
  } catch (err) { next(err); }
};

// GET /api/auctions/:id
const getAuctionById = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT a.auction_id, a.start_date, a.end_date, a.status,
              s.staff_id, s.name AS auctioneer, s.role,
              fn_get_auction_status(a.auction_id) AS live_status
       FROM   auction a
       JOIN   staff   s ON s.staff_id = a.staff_id
       WHERE  a.auction_id = :id`,
      [req.params.id]
    );
    if (!result.rows.length) return res.status(404).json({ error: 'Auction not found' });
    res.json(result.rows[0]);
  } catch (err) { next(err); }
};

// GET /api/auctions/:id/items
const getAuctionItems = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT ai.auction_item_id, ai.starting_price,
              aw.artwork_id, aw.title, aw.type, aw.year_created, aw.base_price,
              ar.name AS artist_name,
              fn_get_highest_bid(ai.auction_item_id) AS current_highest_bid,
              COUNT(b.bid_id) AS total_bids
       FROM   auction_item  ai
       JOIN   artwork        aw ON aw.artwork_id      = ai.artwork_id
       JOIN   artist         ar ON ar.artist_id       = aw.artist_id
       LEFT JOIN bid         b  ON b.auction_item_id  = ai.auction_item_id
       WHERE  ai.auction_id = :id
       GROUP BY ai.auction_item_id, ai.starting_price,
                aw.artwork_id, aw.title, aw.type, aw.year_created, aw.base_price, ar.name
       ORDER BY ai.auction_item_id`,
      [req.params.id]
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

// POST /api/auctions
const createAuction = async (req, res, next) => {
  const { start_date, end_date, staff_id } = req.body;
  if (!start_date || !end_date || !staff_id)
    return res.status(400).json({ error: 'start_date, end_date and staff_id are required' });
  try {
    const result = await db.execute(
      `INSERT INTO auction (auction_id, start_date, end_date, status, staff_id)
       VALUES (auction_seq.NEXTVAL, TO_DATE(:start_date,'YYYY-MM-DD'),
               TO_DATE(:end_date,'YYYY-MM-DD'), 'Active', :staff_id)
       RETURNING auction_id INTO :new_id`,
      { start_date, end_date, staff_id, new_id: { dir: require('oracledb').BIND_OUT, type: require('oracledb').NUMBER } }
    );
    res.status(201).json({ message: 'Auction created', auction_id: result.outBinds.new_id[0] });
  } catch (err) { next(err); }
};

// POST /api/auctions/:id/close  — calls proc_close_auction
const closeAuction = async (req, res, next) => {
  try {
    await db.callProcedure(
      `BEGIN proc_close_auction(:auction_id); END;`,
      { auction_id: req.params.id }
    );
    res.json({ message: `Auction ${req.params.id} closed successfully` });
  } catch (err) { next(err); }
};

// POST /api/auctions/:id/items  — add artwork to auction
const addAuctionItem = async (req, res, next) => {
  const { artwork_id, starting_price } = req.body;
  if (!artwork_id || !starting_price)
    return res.status(400).json({ error: 'artwork_id and starting_price are required' });
  try {
    const result = await db.execute(
      `INSERT INTO auction_item (auction_item_id, auction_id, artwork_id, starting_price)
       VALUES (auction_item_seq.NEXTVAL, :auction_id, :artwork_id, :starting_price)
       RETURNING auction_item_id INTO :new_id`,
      { auction_id: req.params.id, artwork_id, starting_price,
        new_id: { dir: require('oracledb').BIND_OUT, type: require('oracledb').NUMBER } }
    );
    res.status(201).json({ message: 'Item added to auction',
                           auction_item_id: result.outBinds.new_id[0] });
  } catch (err) { next(err); }
};

// GET /api/auctions/active  — uses vw_active_auctions view
const getActiveAuctions = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT * FROM vw_active_auctions ORDER BY auction_id`
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

// GET /api/auctions/results  — uses vw_auction_results view
const getAuctionResults = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT * FROM vw_auction_results ORDER BY auction_id`
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

module.exports = { getAllAuctions, getAuctionById, getAuctionItems,
                   createAuction, closeAuction, addAuctionItem,
                   getActiveAuctions, getAuctionResults };
