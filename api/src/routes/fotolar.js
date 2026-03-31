const router = require('express').Router();
const db = require('../db');
const multer = require('multer');
const path = require('path');

const storage = multer.diskStorage({
  destination: path.join(__dirname, '..', '..', 'uploads'),
  filename: (req, file, cb) => {
    const unique = Date.now() + '-' + Math.round(Math.random() * 1e6);
    cb(null, unique + path.extname(file.originalname));
  }
});
const upload = multer({ storage, limits: { fileSize: 50 * 1024 * 1024 } });

router.get('/fotolar', async (req, res) => {
  try {
    const r = await db.query('SELECT * FROM fotolar ORDER BY tarix DESC LIMIT 50');
    res.json({ status: 'ok', data: r.rows });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

router.get('/fotolar/layihe/:kod', async (req, res) => {
  try {
    const r = await db.query(
      'SELECT * FROM fotolar WHERE layihe_kodu = $1 ORDER BY tarix DESC',
      [req.params.kod]
    );
    res.json({ status: 'ok', data: r.rows });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

router.post('/fotolar', upload.single('foto'), async (req, res) => {
  try {
    if (!req.file) return res.json({ status: 'error', message: 'Fayl yüklənmədi' });

    const { layihe_kod, foto_tipi, tesvir, yukleyen } = req.body;
    const lay = await db.query('SELECT id FROM layiheler WHERE kod = $1', [layihe_kod]);
    const layihe_id = lay.rows.length > 0 ? lay.rows[0].id : null;

    await db.query(
      `INSERT INTO fotolar (layihe_id, layihe_kodu, fayl_adi, fayl_yolu, foto_tipi, tesvir, yukleyen)
       VALUES ($1,$2,$3,$4,$5,$6,$7)`,
      [layihe_id, layihe_kod, req.file.originalname, '/uploads/' + req.file.filename, foto_tipi, tesvir, yukleyen || 'anonim']
    );

    res.json({ status: 'ok', message: 'Foto yükləndi' });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

module.exports = router;
