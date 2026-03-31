const router = require('express').Router();
const db = require('../db');
const Anthropic = require('@anthropic-ai/sdk');

function getClient() {
  if (!process.env.ANTHROPIC_API_KEY) return null;
  return new Anthropic();
}

async function askClaude(systemPrompt, userPrompt, modul) {
  const client = getClient();
  if (!client) {
    return { cavab: 'ANTHROPIC_API_KEY təyin edilməyib. .env faylına əlavə edin.', tokenler: 0, muddet_ms: 0, model: 'yoxdur' };
  }

  const start = Date.now();
  const model = process.env.AI_MODEL || 'claude-sonnet-4-20250514';

  const msg = await client.messages.create({
    model,
    max_tokens: 4096,
    system: systemPrompt,
    messages: [{ role: 'user', content: userPrompt }]
  });

  const cavab = msg.content[0].text;
  const tokenler = msg.usage.input_tokens + msg.usage.output_tokens;
  const muddet_ms = Date.now() - start;

  await db.query(
    `INSERT INTO ai_loglar (modul, sorgu, cavab, model, token_sayi, muddet_ms, ugurlu)
     VALUES ($1,$2,$3,$4,$5,$6,true)`,
    [modul, userPrompt.substring(0, 200), cavab.substring(0, 500), model, tokenler, muddet_ms]
  );

  return { cavab, tokenler, muddet_ms, model };
}

const SYSTEM = `Sən Azərbaycan Respublikası Təhsil Nazirliyinin Təmir-Tikinti İdarəsinin AI köməkçisisən.
Cavabları Azərbaycan dilində, peşəkar üslubda, markdown formatında ver.
Rəqəmləri AZN valyutasında göstər. Konkret tövsiyələr ver.`;

router.post('/ai/layihe-analiz', async (req, res) => {
  try {
    const { kod } = req.body;
    const lay = await db.query('SELECT * FROM v_layihe_tam WHERE kod = $1', [kod]);
    if (lay.rows.length === 0) return res.json({ status: 'error', message: 'Layihə tapılmadı' });
    const d = lay.rows[0];

    const mer = await db.query('SELECT * FROM merheleler WHERE layihe_id = $1 ORDER BY sira_no', [d.id]);
    const bud = await db.query('SELECT * FROM budceler WHERE layihe_id = $1', [d.id]);

    const prompt = `Bu layihəni analiz et və tövsiyələr ver:
Layihə: ${d.kod} — ${d.layihe_adi}
Region: ${d.region} (${d.zona})
Status: ${d.status} | Prioritet: ${d.prioritet}
Büdcə: ${d.plan_budce} AZN | Xərc: ${d.faktiki_xerc} AZN | İcra: ${d.icra_faizi}%
Mərhələlər: ${JSON.stringify(mer.rows)}
Büdcə bölgüsü: ${JSON.stringify(bud.rows)}

Güclü/zəif tərəflər, risklər, tövsiyələr ver.`;

    const ai = await askClaude(SYSTEM, prompt, 'layihe-analiz');

    res.json({
      status: 'ok',
      data: {
        ai_analiz: ai.cavab,
        tokenler: ai.tokenler,
        muddet_ms: ai.muddet_ms,
        model: ai.model,
        layihe: { kod: d.kod, ad: d.layihe_adi, region: d.region, icra: d.icra_faizi, budje: `${d.plan_budce} AZN` }
      }
    });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

router.post('/ai/hesabat', async (req, res) => {
  try {
    const stats = await db.query(`SELECT * FROM v_zona_xulase`);
    const lays = await db.query(`SELECT kod, layihe_adi, status, icra_faizi, plan_budce, faktiki_xerc, budje_veziyyeti FROM v_layihe_tam`);
    const mats = await db.query(`SELECT ad, veziyyet, ehtiyat_faizi FROM v_material_veziyyet WHERE veziyyet != 'Normal'`);

    const prompt = `Respublika miqyasında yekun hesabat hazırla:
Zonalar: ${JSON.stringify(stats.rows)}
Layihələr: ${JSON.stringify(lays.rows)}
Kritik materiallar: ${JSON.stringify(mats.rows)}

Hər zona üzrə qısa xülasə, problem layihələr, material çatışmazlıqları, ümumi tövsiyələr ver.`;

    const ai = await askClaude(SYSTEM, prompt, 'hesabat');

    res.json({
      status: 'ok',
      data: { ai_hesabat: ai.cavab, tokenler: ai.tokenler, muddet_ms: ai.muddet_ms, model: ai.model }
    });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

router.post('/ai/sual', async (req, res) => {
  try {
    const { sual } = req.body;

    const stats = await db.query('SELECT * FROM v_zona_xulase');
    const lays = await db.query('SELECT kod, layihe_adi, status, icra_faizi, plan_budce, faktiki_xerc FROM v_layihe_tam');

    const prompt = `İstifadəçi sualı: ${sual}

Mövcud data:
Zonalar: ${JSON.stringify(stats.rows)}
Layihələr: ${JSON.stringify(lays.rows)}

Sualı ətraflı cavabla.`;

    const ai = await askClaude(SYSTEM, prompt, 'sual');

    res.json({
      status: 'ok',
      data: { cavab: ai.cavab, tokenler: ai.tokenler, muddet_ms: ai.muddet_ms, model: ai.model }
    });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

router.get('/ai/loglar', async (req, res) => {
  try {
    const r = await db.query('SELECT * FROM ai_loglar ORDER BY tarix DESC LIMIT 20');
    res.json({ status: 'ok', data: r.rows });
  } catch (e) {
    res.json({ status: 'error', message: e.message });
  }
});

module.exports = router;
