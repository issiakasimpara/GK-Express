const express = require('express');
const router = express.Router();
const parcelController = require('../controllers/parcelController');

router.get('/', parcelController.getAllParcels);
router.post('/', parcelController.createParcel);
router.patch('/:id/status', parcelController.updateParcelStatus);

module.exports = router;
