const router = require('express').Router();
const db = require('../db');

router.get('/materiallar', async (req, res) => {
  try {
    const r = await db.query('SELECT * FROM v_material_veziyyet ORDER BY kateqoriya, ad');
    res.json({ status: 'ok', data: r.rows });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

module.exports = router;
