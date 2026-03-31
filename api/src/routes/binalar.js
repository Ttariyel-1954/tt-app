const router = require('express').Router();
const db = require('../db');

router.get('/binalar', async (req, res) => {
  try {
    const data = await db.query(`
      SELECT b.*, r.name AS region, bt.name AS bina_tipi
      FROM binalar b
      LEFT JOIN regions r ON b.region_id = r.id
      LEFT JOIN building_types bt ON b.bina_tipi_id = bt.id
      ORDER BY b.ad
    `);
    const stat = await db.query(`
      SELECT
        count(*) FILTER (WHERE veziyyet='ela') AS ela,
        count(*) FILTER (WHERE veziyyet='yaxsi') AS yaxsi,
        count(*) FILTER (WHERE veziyyet='kafi') AS kafi,
        count(*) FILTER (WHERE veziyyet='pis') AS pis,
        count(*) FILTER (WHERE veziyyet='qezali') AS qezali
      FROM binalar
    `);
    res.json({ status: 'ok', data: data.rows, statistika: stat.rows[0] });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

router.post('/binalar', async (req, res) => {
  try {
    const { ad, region_id, bina_tipi_id, mertebe_sayi, otaq_sayi, sahe, tikilme_ili, son_temir_ili, veziyyet } = req.body;
    await db.query(
      `INSERT INTO binalar (ad, region_id, bina_tipi_id, mertebe_sayi, otaq_sayi, sahe, tikilme_ili, son_temir_ili, veziyyet)
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9)`,
      [ad, region_id, bina_tipi_id, mertebe_sayi, otaq_sayi, sahe, tikilme_ili, son_temir_ili, veziyyet]
    );
    res.json({ status: 'ok', message: 'Bina əlavə edildi' });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

module.exports = router;
