# tt-app — Təmir-Tikinti İdarəetmə Sistemi

Təmir-tikinti şirkəti üçün tam idarəetmə tətbiqi. Bir `docker compose up` əmri ilə işə düşür.

## Arxitektura

```
┌─────────┐     ┌───────────┐     ┌────────────┐     ┌────────────┐
│  Nginx  │────▶│  R Shiny  │────▶│  Node.js   │────▶│ PostgreSQL │
│  :80    │     │  Dashboard │     │  API :3001 │     │   :5432    │
└─────────┘     └───────────┘     └──────┬─────┘     └────────────┘
                                         │
                                    Claude AI API
```

**4 konteyner:** nginx (reverse proxy) + R Shiny (UI) + Node.js (API) + PostgreSQL (DB)

## Tez Başlanğıc

```bash
git clone https://github.com/Ttariyel-1954/tt-app.git
cd tt-app
cp .env.example .env       # ANTHROPIC_API_KEY əlavə edin (AI üçün)
docker compose up -d
```

Brauzer: **http://localhost**

## Funksionallıq

| Modul | Təsvir |
|-------|--------|
| Dashboard | KPI-lər, iqtisadi zonalar, server status |
| Layihələr | CRUD, icra faizi, büdcə izləmə, mərhələlər |
| Binalar | 25 bina, vəziyyət statistikası, yeni bina əlavəsi |
| Materiallar | 40 material, anbar giriş/çıxış, kritik səviyyə xəbərdarlığı |
| İşçilər | Kadr siyahısı, yeni işçi əlavəsi |
| Büdcə/Ödəniş | Layihə üzrə ödəniş qeydiyyatı |
| Foto | Əvvəl/sonra şəkil yükləmə |
| AI Köməkçi | Claude ilə layihə analizi, hesabat, sərbəst sual |
| Regionlar | 77 region, iqtisadi zonalar |

## Environment Variables

| Dəyişən | Təsvir | Default |
|---------|--------|---------|
| `DB_PASS` | PostgreSQL parol | `tt2026secure` |
| `ANTHROPIC_API_KEY` | Claude AI açarı | _(boş — AI işləməz)_ |
| `AI_MODEL` | AI model | `claude-sonnet-4-20250514` |
| `PORT` | Xarici port | `80` |

## Deploy (VPS)

```bash
# 1. Serverdə Docker quraşdırın
# 2. Reponu klonlayın
git clone https://github.com/Ttariyel-1954/tt-app.git
cd tt-app

# 3. .env yaradın
cp .env.example .env
nano .env  # API key və parolu dəyişin

# 4. İşə salın
docker compose up -d

# 5. Statusu yoxlayın
docker compose ps
docker compose logs -f api
```

## İnkişaf (Development)

```bash
# Yalnız DB-ni işə salın
docker compose up -d postgres

# API-ni lokal işə salın
cd api && npm install && npm run dev

# Dashboard-u lokal işə salın
cd dashboard && Rscript -e "shiny::runApp('app.R', port=3838)"
```
