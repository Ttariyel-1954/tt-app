const router = require('express').Router();
const db = require('../db');

router.get('/statistika', async (req, res) => {
  try {
    const kpi = await db.query(`
      SELECT
        (SELECT count(*) FROM layiheler) AS layihe_sayi,
        (SELECT count(*) FROM layiheler WHERE status='icrada') AS icrada,
        (SELECT COALESCE(sum(plan_budce),0) FROM layiheler) AS umumi_budce,
        (SELECT COALESCE(sum(faktiki_xerc),0) FROM layiheler) AS umumi_xerc,
        (SELECT ROUND(AVG(icra_faizi),1) FROM layiheler WHERE status='icrada') AS orta_icra,
        (SELECT count(*) FROM layiheler WHERE faktiki_xerc > plan_budce) AS budje_ashimi,
        (SELECT count(DISTINCT id) FROM regions) AS region_sayi,
        (SELECT count(*) FROM isciler WHERE status='aktiv') AS isci_sayi,
        (SELECT count(*) FROM materiallar) AS material_sayi
    `);

    const zonalar = await db.query('SELECT * FROM v_zona_xulase');

    res.json({
      status: 'ok',
      kpi: kpi.rows[0],
      zonalar: zonalar.rows
    });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

module.exports = router;
