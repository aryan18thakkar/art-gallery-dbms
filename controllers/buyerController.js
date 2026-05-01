// controllers/buyerController.js
const db = require('../db/connection');

// GET /api/buyers
const getAllBuyers = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT buyer_id, name, contact, email FROM buyer ORDER BY name`
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

// GET /api/buyers/:id
const getBuyerById = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT buyer_id, name, contact, email FROM buyer WHERE buyer_id = :id`,
      [req.params.id]
    );
    if (!result.rows.length) return res.status(404).json({ error: 'Buyer not found' });
    res.json(result.rows[0]);
  } catch (err) { next(err); }
};

// GET /api/buyers/:id/purchases  — uses vw_buyer_purchases
const getBuyerPurchases = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT * FROM vw_buyer_purchases WHERE buyer_id = :id ORDER BY payment_date DESC`,
      [req.params.id]
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

// GET /api/buyers/:id/total-spent
const getBuyerTotal = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT fn_get_buyer_total(:id) AS total_spent FROM dual`,
      [req.params.id]
    );
    res.json(result.rows[0]);
  } catch (err) { next(err); }
};

// POST /api/buyers  — calls proc_add_buyer
const createBuyer = async (req, res, next) => {
  const { name, contact, email } = req.body;
  if (!name || !email)
    return res.status(400).json({ error: 'name and email are required' });
  try {
    await db.callProcedure(
      `BEGIN proc_add_buyer(:name, :contact, :email); END;`,
      { name, contact: contact || null, email }
    );
    res.status(201).json({ message: `Buyer '${name}' registered successfully` });
  } catch (err) { next(err); }
};

// PUT /api/buyers/:id
const updateBuyer = async (req, res, next) => {
  const { name, contact, email } = req.body;
  try {
    const result = await db.execute(
      `UPDATE buyer
       SET    name    = NVL(:name,    name),
              contact = NVL(:contact, contact),
              email   = NVL(:email,   email)
       WHERE  buyer_id = :id`,
      { name: name || null, contact: contact || null, email: email || null, id: req.params.id }
    );
    if (result.rowsAffected === 0) return res.status(404).json({ error: 'Buyer not found' });
    res.json({ message: 'Buyer updated successfully' });
  } catch (err) { next(err); }
};

// DELETE /api/buyers/:id
const deleteBuyer = async (req, res, next) => {
  try {
    const result = await db.execute(
      `DELETE FROM buyer WHERE buyer_id = :id`, [req.params.id]
    );
    if (result.rowsAffected === 0) return res.status(404).json({ error: 'Buyer not found' });
    res.json({ message: 'Buyer deleted successfully' });
  } catch (err) { next(err); }
};

module.exports = { getAllBuyers, getBuyerById, getBuyerPurchases,
                   getBuyerTotal, createBuyer, updateBuyer, deleteBuyer };
