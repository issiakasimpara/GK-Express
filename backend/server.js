require('dotenv').config();
const express = require('express');
const cors = require('cors');

const app = express();

// Middleware
app.use(cors());
app.use(express.json());

// Routes
const parcelRoutes = require('./routes/parcelRoutes');
const authRoutes = require('./routes/authRoutes');
const officeRoutes = require('./routes/officeRoutes');

app.use('/api/parcels', parcelRoutes);
app.use('/api/auth', authRoutes);
app.use('/api/offices', officeRoutes);

// Root Endpoint
app.get('/', (req, res) => {
  res.send('GK Express Backend is Running');
});

// Start server
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
});
