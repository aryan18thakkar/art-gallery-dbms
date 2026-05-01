// routes/artists.js
const router = require('express').Router();
const c = require('../controllers/artistController');

router.get('/',           c.getAllArtists);
router.get('/:id',        c.getArtistById);
router.get('/:id/artworks', c.getArtistArtworks);
router.get('/:id/stats',  c.getArtistStats);
router.post('/',          c.createArtist);
router.put('/:id',        c.updateArtist);
router.delete('/:id',     c.deleteArtist);

module.exports = router;
