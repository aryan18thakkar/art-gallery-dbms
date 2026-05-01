// routes/artworks.js
const router = require('express').Router();
const c = require('../controllers/artworkController');

router.get('/',                       c.getAllArtworks);
router.get('/:id',                    c.getArtworkById);
router.get('/:id/ownership-history',  c.getOwnershipHistory);
router.post('/',                      c.createArtwork);
router.put('/:id',                    c.updateArtwork);
router.delete('/:id',                 c.deleteArtwork);

module.exports = router;
