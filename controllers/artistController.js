// controllers/artistController.js
const db = require('../db/connection');

// GET /api/artists
const getAllArtists = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT artist_id, name, country, birth_year FROM artist ORDER BY name`
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

// GET /api/artists/:id
const getArtistById = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT artist_id, name, country, birth_year FROM artist WHERE artist_id = :id`,
      [req.params.id]
    );
    if (!result.rows.length) return res.status(404).json({ error: 'Artist not found' });
    res.json(result.rows[0]);
  } catch (err) { next(err); }
};

// GET /api/artists/:id/artworks
const getArtistArtworks = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT aw.artwork_id, aw.title, aw.year_created, aw.type, aw.base_price,
              c.category_name,
              fn_get_current_owner(aw.artwork_id) AS current_owner
       FROM   artwork   aw
       LEFT JOIN category c ON c.category_id = aw.category_id
       WHERE  aw.artist_id = :id
       ORDER BY aw.year_created`,
      [req.params.id]
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

// POST /api/artists   — calls proc_add_artist
const createArtist = async (req, res, next) => {
  const { name, country, birth_year } = req.body;
  if (!name) return res.status(400).json({ error: 'name is required' });
  try {
    await db.callProcedure(
      `BEGIN proc_add_artist(:name, :country, :birth_year); END;`,
      { name, country: country || null, birth_year: birth_year || null }
    );
    res.status(201).json({ message: `Artist '${name}' added successfully` });
  } catch (err) { next(err); }
};

// PUT /api/artists/:id
const updateArtist = async (req, res, next) => {
  const { name, country, birth_year } = req.body;
  try {
    const result = await db.execute(
      `UPDATE artist
       SET    name       = NVL(:name,       name),
              country    = NVL(:country,    country),
              birth_year = NVL(:birth_year, birth_year)
       WHERE  artist_id  = :id`,
      { name: name || null, country: country || null,
        birth_year: birth_year || null, id: req.params.id }
    );
    if (result.rowsAffected === 0) return res.status(404).json({ error: 'Artist not found' });
    res.json({ message: 'Artist updated successfully' });
  } catch (err) { next(err); }
};

// DELETE /api/artists/:id
const deleteArtist = async (req, res, next) => {
  try {
    const result = await db.execute(
      `DELETE FROM artist WHERE artist_id = :id`,
      [req.params.id]
    );
    if (result.rowsAffected === 0) return res.status(404).json({ error: 'Artist not found' });
    res.json({ message: 'Artist deleted successfully' });
  } catch (err) { next(err); }
};

// GET /api/artists/:id/stats
const getArtistStats = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT fn_get_artist_artwork_count(:id) AS artwork_count FROM dual`,
      [req.params.id]
    );
    res.json(result.rows[0]);
  } catch (err) { next(err); }
};

module.exports = { getAllArtists, getArtistById, getArtistArtworks,
                   createArtist, updateArtist, deleteArtist, getArtistStats };
