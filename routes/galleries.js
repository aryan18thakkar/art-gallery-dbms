// routes/galleries.js
const router = require('express').Router();
const c = require('../controllers/galleryController');

router.get('/exhibitions',              c.getAllExhibitions);
router.get('/',                         c.getAllGalleries);
router.get('/:id',                      c.getGalleryById);
router.get('/:id/exhibitions',          c.getGalleryExhibitions);
router.post('/',                        c.createGallery);
router.post('/exhibitions',             c.createExhibition);

module.exports = router;
