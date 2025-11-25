const express = require('express');
const router = express.Router();
const officeController = require('../controllers/officeController');
const { verifyToken } = require('../middleware/auth');

// All office routes require authentication
router.get('/', verifyToken, officeController.getAllOffices);
router.get('/:id', verifyToken, officeController.getOfficeById);

module.exports = router;
