// controllers/galleryController.js
const db = require('../db/connection');

// GET /api/galleries
const getAllGalleries = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT * FROM vw_gallery_exhibitions ORDER BY gallery_name`
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

// GET /api/galleries/:id
const getGalleryById = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT gallery_id, name, location, contact FROM gallery WHERE gallery_id = :id`,
      [req.params.id]
    );
    if (!result.rows.length) return res.status(404).json({ error: 'Gallery not found' });
    res.json(result.rows[0]);
  } catch (err) { next(err); }
};

// GET /api/galleries/:id/exhibitions
const getGalleryExhibitions = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT exhibition_id, title, start_date, end_date,
              CASE WHEN SYSDATE BETWEEN start_date AND end_date THEN 'Active'
                   WHEN SYSDATE < start_date THEN 'Upcoming'
                   ELSE 'Past'
              END AS status
       FROM   exhibition
       WHERE  gallery_id = :id
       ORDER BY start_date DESC`,
      [req.params.id]
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

// POST /api/galleries
const createGallery = async (req, res, next) => {
  const { name, location, contact } = req.body;
  if (!name) return res.status(400).json({ error: 'name is required' });
  try {
    const result = await db.execute(
      `INSERT INTO gallery (gallery_id, name, location, contact)
       VALUES (gallery_seq.NEXTVAL, :name, :location, :contact)
       RETURNING gallery_id INTO :new_id`,
      { name, location: location || null, contact: contact || null,
        new_id: { dir: require('oracledb').BIND_OUT, type: require('oracledb').NUMBER } }
    );
    res.status(201).json({ message: `Gallery '${name}' created`,
                           gallery_id: result.outBinds.new_id[0] });
  } catch (err) { next(err); }
};

// ---- EXHIBITIONS ----

// GET /api/exhibitions
const getAllExhibitions = async (req, res, next) => {
  try {
    const result = await db.execute(
      `SELECT e.exhibition_id, e.title, e.start_date, e.end_date,
              g.name AS gallery_name, g.location,
              CASE WHEN SYSDATE BETWEEN e.start_date AND e.end_date THEN 'Active'
                   WHEN SYSDATE < e.start_date THEN 'Upcoming'
                   ELSE 'Past'
              END AS status
       FROM   exhibition e
       JOIN   gallery    g ON g.gallery_id = e.gallery_id
       ORDER BY e.start_date DESC`
    );
    res.json(result.rows);
  } catch (err) { next(err); }
};

// POST /api/exhibitions
const createExhibition = async (req, res, next) => {
  const { title, start_date, end_date, gallery_id } = req.body;
  if (!title || !start_date || !end_date || !gallery_id)
    return res.status(400).json({ error: 'title, start_date, end_date and gallery_id are required' });
  try {
    const result = await db.execute(
      `INSERT INTO exhibition (exhibition_id, title, start_date, end_date, gallery_id)
       VALUES (exhibition_seq.NEXTVAL, :title,
               TO_DATE(:start_date,'YYYY-MM-DD'), TO_DATE(:end_date,'YYYY-MM-DD'), :gallery_id)
       RETURNING exhibition_id INTO :new_id`,
      { title, start_date, end_date, gallery_id,
        new_id: { dir: require('oracledb').BIND_OUT, type: require('oracledb').NUMBER } }
    );
    res.status(201).json({ message: `Exhibition '${title}' created`,
                           exhibition_id: result.outBinds.new_id[0] });
  } catch (err) { next(err); }
};

module.exports = { getAllGalleries, getGalleryById, getGalleryExhibitions,
                   createGallery, getAllExhibitions, createExhibition };
