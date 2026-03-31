const router = require('express').Router();
const db = require('../db');

router.get('/anbar', async (req, res) => {
  try {
    const r = await db.query(`
      SELECT ah.*, m.ad AS material
      FROM anbar_hereketler ah
      LEFT JOIN materiallar m ON ah.material_id = m.id
      ORDER BY ah.tarix DESC LIMIT 50
    `);
    res.json({ status: 'ok', data: r.rows });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

router.post('/anbar', async (req, res) => {
  try {
    const { material_kod, nov, miqdar, qeyd, layihe_kod } = req.body;

    const mat = await db.query('SELECT * FROM materiallar WHERE kod = $1', [material_kod]);
    if (mat.rows.length === 0) return res.json({ status: 'error', message: 'Material tapılmadı' });
    const m = mat.rows[0];

    if (nov === 'cixis' && m.cari_miqdar < miqdar) {
      return res.json({ status: 'error', message: `Kifayət qədər material yoxdur (mövcud: ${m.cari_miqdar})` });
    }

    const umumi = miqdar * m.vahid_qiymeti;
    let layihe_id = null;
    if (layihe_kod) {
      const l = await db.query('SELECT id FROM layiheler WHERE kod = $1', [layihe_kod]);
      if (l.rows.length > 0) layihe_id = l.rows[0].id;
    }

    await db.query(
      `INSERT INTO anbar_hereketler (material_id, layihe_id, nov, miqdar, vahid_qiymeti, umumi_mebleg, qeyd)
       VALUES ($1,$2,$3,$4,$5,$6,$7)`,
      [m.id, layihe_id, nov, miqdar, m.vahid_qiymeti, umumi]
    );

    const delta = nov === 'giris' ? miqdar : -miqdar;
    await db.query('UPDATE materiallar SET cari_miqdar = cari_miqdar + $1 WHERE id = $2', [delta, m.id]);

    res.json({ status: 'ok', message: `${nov === 'giris' ? 'Daxil edildi' : 'Çıxarıldı'}: ${miqdar} ${m.olcu_vahidi}` });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

module.exports = router;
