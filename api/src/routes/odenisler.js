const router = require('express').Router();
const db = require('../db');

router.post('/odenisler', async (req, res) => {
  try {
    const { layihe_kod, mebleg, kateqoriya, odeme_usulu, qeyd } = req.body;
    const lay = await db.query('SELECT id FROM layiheler WHERE kod = $1', [layihe_kod]);
    if (lay.rows.length === 0) return res.json({ status: 'error', message: 'Layihə tapılmadı' });

    await db.query(
      `INSERT INTO odenisler (layihe_id, mebleg, kateqoriya, odeme_usulu, qeyd)
       VALUES ($1,$2,$3,$4,$5)`,
      [lay.rows[0].id, mebleg, kateqoriya, odeme_usulu, qeyd]
    );

    await db.query(
      'UPDATE layiheler SET faktiki_xerc = faktiki_xerc + $1 WHERE kod = $2',
      [mebleg, layihe_kod]
    );

    res.json({ status: 'ok', message: `${mebleg} AZN ödəniş qeydə alındı` });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

router.get('/odenisler/layihe/:kod', async (req, res) => {
  try {
    const lay = await db.query('SELECT id FROM layiheler WHERE kod = $1', [req.params.kod]);
    if (lay.rows.length === 0) return res.json({ status: 'ok', odenisler: [] });

    const r = await db.query(
      'SELECT * FROM odenisler WHERE layihe_id = $1 ORDER BY tarix DESC',
      [lay.rows[0].id]
    );

    const total = await db.query(
      'SELECT COALESCE(sum(mebleg),0) AS toplam FROM odenisler WHERE layihe_id = $1',
      [lay.rows[0].id]
    );

    res.json({ status: 'ok', odenisler: r.rows, toplam: total.rows[0].toplam });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

module.exports = router;
