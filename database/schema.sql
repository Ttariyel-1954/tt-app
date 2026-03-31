-- ═══════════════════════════════════════════════════════════════
-- TƏMİR-TİKİNTİ İDARƏSİ — DATABASE SCHEMA
-- ═══════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS regions (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    region_type VARCHAR(30) NOT NULL,
    iqtisadi_zone VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS building_types (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT
);

CREATE TABLE IF NOT EXISTS departamentler (
    id SERIAL PRIMARY KEY,
    ad VARCHAR(100) NOT NULL,
    kod VARCHAR(10) UNIQUE NOT NULL,
    tesvir TEXT,
    aktiv BOOLEAN DEFAULT true
);

CREATE TABLE IF NOT EXISTS isciler (
    id SERIAL PRIMARY KEY,
    ad VARCHAR(50) NOT NULL,
    soyad VARCHAR(50) NOT NULL,
    ata_adi VARCHAR(50),
    telefon VARCHAR(20),
    email VARCHAR(100),
    ise_baslama_tarixi DATE,
    maas NUMERIC(10,2) DEFAULT 0,
    status VARCHAR(20) DEFAULT 'aktiv',
    rol VARCHAR(20) DEFAULT 'operator',
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS materiallar (
    id SERIAL PRIMARY KEY,
    ad VARCHAR(100) NOT NULL,
    kod VARCHAR(20) UNIQUE NOT NULL,
    kateqoriya VARCHAR(50),
    olcu_vahidi VARCHAR(20),
    vahid_qiymeti NUMERIC(10,2) DEFAULT 0,
    min_ehtiyat NUMERIC(12,2) DEFAULT 0,
    cari_miqdar NUMERIC(12,2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS binalar (
    id SERIAL PRIMARY KEY,
    ad VARCHAR(200) NOT NULL,
    region_id INTEGER REFERENCES regions(id),
    bina_tipi_id INTEGER REFERENCES building_types(id),
    mertebe_sayi INTEGER DEFAULT 1,
    otaq_sayi INTEGER DEFAULT 1,
    sahe NUMERIC(10,2) DEFAULT 0,
    tikilme_ili INTEGER,
    son_temir_ili INTEGER,
    veziyyet VARCHAR(20) DEFAULT 'kafi',
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS layiheler (
    id SERIAL PRIMARY KEY,
    ad VARCHAR(200) NOT NULL,
    kod VARCHAR(20) UNIQUE NOT NULL,
    region_id INTEGER REFERENCES regions(id),
    bina_id INTEGER REFERENCES binalar(id),
    mesul_id INTEGER REFERENCES isciler(id),
    nov VARCHAR(30) DEFAULT 'cari_temir',
    status VARCHAR(30) DEFAULT 'planlasdirma',
    prioritet VARCHAR(20) DEFAULT 'orta',
    baslama_tarixi DATE,
    bitme_tarixi DATE,
    plan_budce NUMERIC(14,2) DEFAULT 0,
    faktiki_xerc NUMERIC(14,2) DEFAULT 0,
    icra_faizi INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS budceler (
    id SERIAL PRIMARY KEY,
    layihe_id INTEGER REFERENCES layiheler(id) ON DELETE CASCADE,
    kateqoriya VARCHAR(50),
    plan_mebleg NUMERIC(14,2) DEFAULT 0,
    faktiki_mebleg NUMERIC(14,2) DEFAULT 0
);

CREATE TABLE IF NOT EXISTS merheleler (
    id SERIAL PRIMARY KEY,
    layihe_id INTEGER REFERENCES layiheler(id) ON DELETE CASCADE,
    ad VARCHAR(100),
    sira_no INTEGER DEFAULT 1,
    icra_faizi INTEGER DEFAULT 0,
    status VARCHAR(20) DEFAULT 'gozleyir'
);

CREATE TABLE IF NOT EXISTS aktlar (
    id SERIAL PRIMARY KEY,
    layihe_id INTEGER REFERENCES layiheler(id) ON DELETE CASCADE,
    akt_no VARCHAR(30),
    akt_tipi VARCHAR(30),
    tarix DATE,
    mebleg NUMERIC(14,2) DEFAULT 0,
    tesvir TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS anbar_hereketler (
    id SERIAL PRIMARY KEY,
    material_id INTEGER REFERENCES materiallar(id),
    layihe_id INTEGER REFERENCES layiheler(id),
    nov VARCHAR(10) NOT NULL, -- giris / cixis
    miqdar NUMERIC(12,2) NOT NULL,
    vahid_qiymeti NUMERIC(10,2) DEFAULT 0,
    umumi_mebleg NUMERIC(14,2) DEFAULT 0,
    qeyd TEXT,
    tarix TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS odenisler (
    id SERIAL PRIMARY KEY,
    layihe_id INTEGER REFERENCES layiheler(id),
    mebleg NUMERIC(14,2) NOT NULL,
    kateqoriya VARCHAR(50),
    odeme_usulu VARCHAR(20) DEFAULT 'bank',
    qeyd TEXT,
    tarix TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS fotolar (
    id SERIAL PRIMARY KEY,
    layihe_id INTEGER REFERENCES layiheler(id),
    layihe_kodu VARCHAR(20),
    fayl_adi VARCHAR(200),
    fayl_yolu VARCHAR(500),
    foto_tipi VARCHAR(30) DEFAULT 'umumi',
    tesvir TEXT,
    yukleyen VARCHAR(100) DEFAULT 'anonim',
    tarix TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS ai_loglar (
    id SERIAL PRIMARY KEY,
    modul VARCHAR(30),
    sorgu TEXT,
    cavab TEXT,
    model VARCHAR(50),
    token_sayi INTEGER DEFAULT 0,
    muddet_ms INTEGER DEFAULT 0,
    ugurlu BOOLEAN DEFAULT true,
    tarix TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS sistem_ayarlari (
    id SERIAL PRIMARY KEY,
    acar VARCHAR(50) UNIQUE NOT NULL,
    deyer TEXT,
    tesvir TEXT
);

-- ═══ VIEWS ═══
CREATE OR REPLACE VIEW v_layihe_tam AS
SELECT l.id, l.kod, l.ad AS layihe_adi, r.name AS region, r.iqtisadi_zone AS zona,
    l.nov, l.status, l.prioritet, l.plan_budce, l.faktiki_xerc, l.icra_faizi,
    l.plan_budce - l.faktiki_xerc AS qaliq,
    CASE WHEN l.faktiki_xerc > l.plan_budce THEN 'ASHIM!' ELSE 'Normal' END AS budje_veziyyeti,
    l.baslama_tarixi, l.bitme_tarixi, b.ad AS bina_adi, b.veziyyet AS bina_veziyyeti,
    i.ad || ' ' || i.soyad AS mesul_sexs
FROM layiheler l LEFT JOIN regions r ON l.region_id = r.id
LEFT JOIN binalar b ON l.bina_id = b.id LEFT JOIN isciler i ON l.mesul_id = i.id;

CREATE OR REPLACE VIEW v_zona_xulase AS
SELECT r.iqtisadi_zone AS zona, count(DISTINCT l.id) AS layihe_sayi,
    count(DISTINCT r.id) AS region_sayi, COALESCE(sum(l.plan_budce),0) AS umumi_budce,
    COALESCE(sum(l.faktiki_xerc),0) AS umumi_xerc, ROUND(AVG(l.icra_faizi),1) AS orta_icra_faizi,
    count(DISTINCT l.id) FILTER (WHERE l.status='icrada') AS icrada,
    count(DISTINCT l.id) FILTER (WHERE l.faktiki_xerc > l.plan_budce) AS budje_ashimi
FROM regions r LEFT JOIN layiheler l ON r.id = l.region_id
GROUP BY r.iqtisadi_zone ORDER BY umumi_budce DESC;

CREATE OR REPLACE VIEW v_material_veziyyet AS
SELECT id, ad, kod, kateqoriya, olcu_vahidi, cari_miqdar, min_ehtiyat, vahid_qiymeti,
    ROUND(cari_miqdar * vahid_qiymeti, 2) AS umumi_deyer,
    CASE WHEN cari_miqdar <= min_ehtiyat THEN 'KRİTİK'
         WHEN cari_miqdar <= min_ehtiyat * 2 THEN 'DİQQƏT' ELSE 'Normal' END AS veziyyet,
    CASE WHEN min_ehtiyat > 0 THEN ROUND((cari_miqdar / min_ehtiyat * 100)::numeric, 0) ELSE 0 END AS ehtiyat_faizi
FROM materiallar ORDER BY (cari_miqdar::float / NULLIF(min_ehtiyat, 0));
