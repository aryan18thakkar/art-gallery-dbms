// controllers/artworkController.js
const db = require('../db/connection');

// GET /api/artworks  — supports ?type=&category_id=&min_price=&max_price=&artist_id=
const getAllArtworks = async (req, res, next) => {
  try {
    const { type, category_id, min_price, max_price, artist_id } = req.query;
    let sql = `SELECT aw.artwork_id, aw.title, aw.year_created, aw.type, aw.base_price,
                      ar.name AS artist_name, ar.country,
                      c.category_name,
                      fn_get_current_owner(aw.artwork_id) AS current_owner
               FROM   artwork  aw
               JOIN   artist   ar ON ar.artist_id  = aw.artist_id
               LEFT JOIN category c ON c.category_id = aw.category_id
               WHERE  1=1`;
    const binds = {};
    if (type)        { sql += ` AND aw.type = :type`;                binds.type        = type; }
    if (category_id) { sql += ` AND aw.category_id = :category_id`; binds.category_id = category_id; }
    if (min_price)   { sql += ` AND aw.base_price >= :min_price`;    binds.min_price   = min_price; }
    if (max_price)   { sql += ` AND aw.base_price <= :max_price`;    binds.max_price   = max_price; }
    if (artist_id)   { sql += ` AND aw.artist_id = :artist_id`;      binds.artist_id   = artist_id; }
    sql += ` ORDER BY aw.title`;
    const result = await db.execute(sql, binds);
    res.json(result.rows);
  } catch (err) { next(err); }
};

// GET /api/artworks/:id
const getArtworkById = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT aw.artwork_id, aw.title, aw.year_created, aw.type, aw.base_price,
              ar.artist_id, ar.name AS artist_name, ar.country, ar.birth_year,
              c.category_id, c.category_name,
              fn_get_current_owner(aw.artwork_id) AS current_owner
       FROM   artwork  aw
       JOIN   artist   ar ON ar.artist_id  = aw.artist_id
       LEFT JOIN category c ON c.category_id = aw.category_id
       WHERE  aw.artwork_id = :id`,
      [req.params.id]
    );
    if (!result.rows.length) return res.status(404).json({ error: 'Artwork not found' });
    res.json(result.rows[0]);
  } catch (err) { next(err); }
};

// POST /api/artworks  — calls proc_add_artwork
const createArtwork = async (req, res, next) => {
  const { title, year_created, type, base_price, artist_id, category_id } = req.body;
  if (!title || !artist_id || !base_price)
    return res.status(400).json({ error: 'title, artist_id and base_price are required' });
  try {
    await db.callProcedure(
      `BEGIN proc_add_artwork(:title, :year, :type, :base_price, :artist_id, :category_id); END;`,
      { title, year: year_created || null, type: type || null,
        base_price, artist_id, category_id: category_id || null }
    );
    res.status(201).json({ message: `Artwork '${title}' added successfully` });
  } catch (err) { next(err); }
};

// PUT /api/artworks/:id
const updateArtwork = async (req, res, next) => {
  const { title, year_created, type, base_price, category_id } = req.body;
  try {
    const result = await db.execute(
      `UPDATE artwork
       SET    title        = NVL(:title,        title),
              year_created = NVL(:year_created, year_created),
              type         = NVL(:type,         type),
              base_price   = NVL(:base_price,   base_price),
              category_id  = NVL(:category_id,  category_id)
       WHERE  artwork_id   = :id`,
      { title: title || null, year_created: year_created || null,
        type: type || null, base_price: base_price || null,
        category_id: category_id || null, id: req.params.id }
    );
    if (result.rowsAffected === 0) return res.status(404).json({ error: 'Artwork not found' });
    res.json({ message: 'Artwork updated successfully' });
  } catch (err) { next(err); }
};

// DELETE /api/artworks/:id
const deleteArtwork = async (req, res, next) => {
  try {
    const result = await db.execute(
      `DELETE FROM artwork WHERE artwork_id = :id`, [req.params.id]
    );
    if (result.rowsAffected === 0) return res.status(404).json({ error: 'Artwork not found' });
    res.json({ message: 'Artwork deleted successfully' });
  } catch (err) { next(err); }
};

// GET /api/artworks/:id/ownership-history
const getOwnershipHistory = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT ownership_id, owner_name, ownership_start_date,
              CASE WHEN ownership_end_date = DATE '2099-12-31'
                   THEN 'Current Owner'
                   ELSE TO_CHAR(ownership_end_date, 'YYYY-MM-DD')
              END AS ownership_end_date
       FROM   ownership
       WHERE  artwork_id = :id
       ORDER BY ownership_start_date DESC`,
      [req.params.id]
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

module.exports = { getAllArtworks, getArtworkById, createArtwork,
                   updateArtwork, deleteArtwork, getOwnershipHistory };
