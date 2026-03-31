const router = require('express').Router();
const db = require('../db');

router.get('/isciler', async (req, res) => {
  try {
    const r = await db.query('SELECT * FROM isciler ORDER BY ad');
    res.json({ status: 'ok', data: r.rows });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

router.post('/isciler', async (req, res) => {
  try {
    const { ad, soyad, ata_adi, telefon, email, maas, rol } = req.body;
    await db.query(
      `INSERT INTO isciler (ad, soyad, ata_adi, telefon, email, maas, rol, status)
       VALUES ($1,$2,$3,$4,$5,$6,$7,'aktiv')`,
      [ad, soyad, ata_adi, telefon, email, maas, rol]
    );
    res.json({ status: 'ok', message: `${ad} ${soyad} əlavə edildi` });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

module.exports = router;
