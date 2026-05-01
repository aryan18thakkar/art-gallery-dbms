// controllers/analyticsController.js
const db = require('../db/connection');

// GET /api/analytics/dashboard  — key KPIs
const getDashboard = async (req, res, next) => {
  try {
    const [artworks, buyers, auctions, revenue] = await Promise.all([
      db.execute(`SELECT COUNT(*) AS total FROM artwork`),
      db.execute(`SELECT COUNT(*) AS total FROM buyer`),
      db.execute(`SELECT COUNT(*) AS total FROM auction WHERE status = 'Active'`),
      db.execute(`SELECT NVL(SUM(amount),0) AS total FROM payment`),
    ]);
    res.json({
      total_artworks:      artworks.rows[0].TOTAL,
      total_buyers:        buyers.rows[0].TOTAL,
      active_auctions:     auctions.rows[0].TOTAL,
      total_revenue:       revenue.rows[0].TOTAL,
    });
  } catch (err) { next(err); }
};

// GET /api/analytics/top-buyers  — buyers ranked by spend
const getTopBuyers = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT bu.name AS buyer_name,
              COUNT(p.payment_id)  AS total_purchases,
              SUM(p.amount)        AS total_spent,
              DENSE_RANK() OVER (ORDER BY SUM(p.amount) DESC) AS spending_rank
       FROM   buyer    bu
       JOIN   bid      b  ON b.buyer_id = bu.buyer_id
       JOIN   payment  p  ON p.bid_id   = b.bid_id
       GROUP BY bu.buyer_id, bu.name
       ORDER BY spending_rank`
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

// GET /api/analytics/top-artists  — artists ranked by portfolio value
const getTopArtists = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT ar.name AS artist_name, ar.country,
              COUNT(aw.artwork_id)  AS total_artworks,
              SUM(aw.base_price)    AS portfolio_value,
              RANK() OVER (ORDER BY SUM(aw.base_price) DESC) AS portfolio_rank
       FROM   artist   ar
       JOIN   artwork  aw ON aw.artist_id = ar.artist_id
       GROUP BY ar.artist_id, ar.name, ar.country
       ORDER BY portfolio_rank`
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

// GET /api/analytics/category-summary
const getCategorySummary = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT c.category_name,
              COUNT(aw.artwork_id) AS total_artworks,
              SUM(aw.base_price)   AS total_value,
              ROUND(AVG(aw.base_price), 2) AS avg_price
       FROM   category  c
       JOIN   artwork   aw ON aw.category_id = c.category_id
       GROUP BY c.category_id, c.category_name
       ORDER BY total_value DESC`
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

// GET /api/analytics/running-revenue
const getRunningRevenue = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT p.payment_date,
              bu.name  AS buyer_name,
              aw.title AS artwork_title,
              p.amount,
              SUM(p.amount) OVER (
                  ORDER BY p.payment_date
                  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
              ) AS running_total
       FROM   payment       p
       JOIN   bid           b  ON b.bid_id           = p.bid_id
       JOIN   buyer         bu ON bu.buyer_id        = b.buyer_id
       JOIN   auction_item  ai ON ai.auction_item_id = b.auction_item_id
       JOIN   artwork       aw ON aw.artwork_id      = ai.artwork_id
       ORDER BY p.payment_date`
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

// GET /api/analytics/bid-rankings
const getBidRankings = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT aw.title AS artwork_title,
              bu.name  AS buyer_name,
              b.bid_amount,
              b.bid_time,
              RANK() OVER (
                  PARTITION BY b.auction_item_id
                  ORDER BY b.bid_amount DESC
              ) AS bid_rank
       FROM   bid           b
       JOIN   auction_item  ai ON ai.auction_item_id = b.auction_item_id
       JOIN   artwork        aw ON aw.artwork_id     = ai.artwork_id
       JOIN   buyer          bu ON bu.buyer_id       = b.buyer_id
       ORDER BY aw.title, bid_rank`
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

// GET /api/analytics/ownership  — uses vw_current_ownership
const getCurrentOwnership = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT * FROM vw_current_ownership ORDER BY artwork_title`
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

module.exports = { getDashboard, getTopBuyers, getTopArtists,
                   getCategorySummary, getRunningRevenue,
                   getBidRankings, getCurrentOwnership };
