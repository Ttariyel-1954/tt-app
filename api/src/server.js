require('dotenv').config();
const express = require('express');
const cors = require('cors');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3001;

app.use(cors());
app.use(express.json());
app.use('/uploads', express.static(path.join(__dirname, '..', 'uploads')));

// Routes
app.use('/api', require('./routes/health'));
app.use('/api', require('./routes/statistika'));
app.use('/api', require('./routes/layiheler'));
app.use('/api', require('./routes/binalar'));
app.use('/api', require('./routes/materiallar'));
app.use('/api', require('./routes/isciler'));
app.use('/api', require('./routes/regions'));
app.use('/api', require('./routes/anbar'));
app.use('/api', require('./routes/odenisler'));
app.use('/api', require('./routes/fotolar'));
app.use('/api', require('./routes/ai'));

app.use((err, req, res, _next) => {
  console.error('Xəta:', err.message);
  res.status(500).json({ status: 'error', message: err.message });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`TT API Server işləyir: http://0.0.0.0:${PORT}`);
});
