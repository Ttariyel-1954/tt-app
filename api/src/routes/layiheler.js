const router = require('express').Router();
const db = require('../db');

router.get('/layiheler', async (req, res) => {
  try {
    let q = 'SELECT * FROM v_layihe_tam';
    const params = [];
    if (req.query.status && req.query.status !== 'hamisi') {
      q += ' WHERE status = $1';
      params.push(req.query.status);
    }
    q += ' ORDER BY kod';
    const r = await db.query(q, params);
    res.json({ status: 'ok', data: r.rows });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

router.get('/layiheler/:kod', async (req, res) => {
  try {
    const lay = await db.query('SELECT * FROM v_layihe_tam WHERE kod = $1', [req.params.kod]);
    if (lay.rows.length === 0) return res.json({ status: 'error', message: 'Tapılmadı' });
    const d = lay.rows[0];
    const mer = await db.query(
      'SELECT * FROM merheleler WHERE layihe_id = $1 ORDER BY sira_no',
      [d.id]
    );
    d.merheleler = mer.rows;
    res.json({ status: 'ok', data: d });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

router.post('/layiheler', async (req, res) => {
  try {
    const { kod, ad, region_id, nov, prioritet, plan_budce } = req.body;
    await db.query(
      `INSERT INTO layiheler (kod, ad, region_id, nov, prioritet, plan_budce, status, icra_faizi)
       VALUES ($1, $2, $3, $4, $5, $6, 'planlasdirma', 0)`,
      [kod, ad, region_id, nov, prioritet, plan_budce]
    );
    res.json({ status: 'ok', message: 'Layihə yaradıldı: ' + kod });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

router.put('/layiheler/:kod', async (req, res) => {
  try {
    const { icra_faizi } = req.body;
    await db.query('UPDATE layiheler SET icra_faizi = $1 WHERE kod = $2', [icra_faizi, req.params.kod]);
    res.json({ status: 'ok', message: 'Yeniləndi' });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

module.exports = router;
