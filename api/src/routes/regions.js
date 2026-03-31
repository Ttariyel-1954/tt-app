const router = require('express').Router();
const db = require('../db');

router.get('/regions', async (req, res) => {
  try {
    const r = await db.query('SELECT * FROM regions ORDER BY id');
    res.json({ status: 'ok', data: r.rows });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

router.get('/regions/zonalar', async (req, res) => {
  try {
    const r = await db.query(`
      SELECT iqtisadi_zone AS zona,
             count(*) AS region_sayi,
             string_agg(name, ', ' ORDER BY name) AS regionlar
      FROM regions GROUP BY iqtisadi_zone ORDER BY zona
    `);
    res.json({ status: 'ok', data: r.rows });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

module.exports = router;
