const router = require('express').Router();
const db = require('../db');

router.get('/health', async (req, res) => {
  try {
    await db.query('SELECT 1');
    res.json({ status: 'ok', database: 'PostgreSQL bağlıdır', timestamp: new Date() });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

module.exports = router;
