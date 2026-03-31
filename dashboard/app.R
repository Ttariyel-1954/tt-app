# ═══════════════════════════════════════════════════════════════
# Təmir-Tikinti İdarəsi — R Shiny Admin Dashboard v4.0
# JavaScript canlı taymer, nizamlanan panel eni, tam CRUD
# ═══════════════════════════════════════════════════════════════

library(shiny)
library(bslib)
library(httr)
library(jsonlite)
library(DT)
library(htmltools)

# ── IP DEYISSƏ BURAYI DEYISDIRIN ─────────────────────────────
# Docker daxilində: Shiny server-side sorğular api konteynerinə gedir
API_URL <- Sys.getenv("API_URL", "http://api:3001/api")

# ── API ───────────────────────────────────────────────────────
api_get <- function(ep) {
  tryCatch({
    r <- GET(paste0(API_URL, ep), timeout(30))
    if (status_code(r) == 200) fromJSON(content(r, "text", encoding = "UTF-8"), flatten = TRUE)
    else list(status = "error", message = paste("HTTP", status_code(r)))
  }, error = function(e) list(status = "error", message = e$message))
}

api_post <- function(ep, bd) {
  tryCatch({
    r <- POST(paste0(API_URL, ep), body = toJSON(bd, auto_unbox = TRUE),
              content_type_json(), timeout(120))
    fromJSON(content(r, "text", encoding = "UTF-8"), flatten = TRUE)
  }, error = function(e) list(status = "error", message = e$message))
}

api_put <- function(ep, bd) {
  tryCatch({
    r <- PUT(paste0(API_URL, ep), body = toJSON(bd, auto_unbox = TRUE),
             content_type_json(), timeout(30))
    fromJSON(content(r, "text", encoding = "UTF-8"), flatten = TRUE)
  }, error = function(e) list(status = "error", message = e$message))
}

fmt <- function(x) {
  x <- as.numeric(x)
  ifelse(is.na(x), "—", paste0(format(round(x), big.mark = " "), " AZN"))
}

tok_cost <- function(t) {
  u <- (t / 1e6) * 9
  sprintf("%.4f USD (%.2f qəpik)", u, u * 170)
}

# ═══════════════════════════════════════════════════════════════
# JAVASCRIPT — Canlı Taymer (client-side, bloklanmır)
# ═══════════════════════════════════════════════════════════════
js_timer <- HTML('
<script>
var aiTimer = null;
var aiStartTime = null;

Shiny.addCustomMessageHandler("startTimer", function(msg) {
  aiStartTime = new Date();
  document.getElementById("ai_timer_box").style.display = "block";
  document.getElementById("ai_waiting_box").style.display = "block";
  document.getElementById("ai_result_box").style.display = "none";
  updateTimer();
  aiTimer = setInterval(updateTimer, 100);
});

Shiny.addCustomMessageHandler("stopTimer", function(msg) {
  if (aiTimer) { clearInterval(aiTimer); aiTimer = null; }
  document.getElementById("ai_waiting_box").style.display = "none";
});

function updateTimer() {
  if (!aiStartTime) return;
  var now = new Date();
  var diff = Math.floor((now - aiStartTime) / 1000);
  var mins = Math.floor(diff / 60);
  var secs = diff % 60;
  var el = document.getElementById("ai_timer_display");
  if (el) el.innerHTML = pad(mins) + ":" + pad(secs);

  // Merheleler
  var s1 = document.getElementById("step1");
  var s2 = document.getElementById("step2");
  var s3 = document.getElementById("step3");
  var s4 = document.getElementById("step4");
  if (s1) s1.className = diff >= 0 ? "step-done" : "step-wait";
  if (s2) s2.className = diff >= 2 ? "step-done" : (diff >= 0 ? "step-active" : "step-wait");
  if (s3) s3.className = diff >= 5 ? "step-active" : (diff >= 2 ? "step-wait" : "step-wait");
  if (s4) s4.className = diff >= 15 ? "step-active" : "step-wait";
}

function pad(n) { return n < 10 ? "0" + n : n; }
</script>
')

# ═══════════════════════════════════════════════════════════════
# CSS
# ═══════════════════════════════════════════════════════════════
app_css <- HTML("
.kpi-box{background:white;border-radius:12px;padding:18px;text-align:center;box-shadow:0 3px 12px rgba(0,0,0,.06);transition:transform .2s;border-top:4px solid}
.kpi-box:hover{transform:translateY(-3px);box-shadow:0 6px 20px rgba(0,0,0,.12)}
.kpi-num{font-size:2em;font-weight:800}.kpi-label{font-size:.85em;color:#888}.kpi-sub{font-size:.78em;color:#aaa;margin-top:3px}
.form-box{background:#f8f9fa;border-radius:10px;padding:18px;margin:8px 0;border:1px solid #e8e8e8}

/* AI dalga animasiya */
.ai-wave span{display:inline-block;width:12px;height:12px;margin:0 4px;background:#7c3aed;border-radius:50%;animation:wave 1.4s infinite}
.ai-wave span:nth-child(2){animation-delay:.2s}.ai-wave span:nth-child(3){animation-delay:.4s}.ai-wave span:nth-child(4){animation-delay:.6s}
@keyframes wave{0%,80%,100%{transform:translateY(0)}40%{transform:translateY(-18px)}}

/* AI shimmer progress bar */
.ai-bar{height:8px;border-radius:4px;overflow:hidden;background:#e0e0e0;margin:15px 0}
.ai-bar .fill{height:100%;width:100%;background:linear-gradient(90deg,#7c3aed,#a78bfa,#c4b5fd,#a78bfa,#7c3aed);background-size:300%;animation:shimmer 2s infinite linear;border-radius:4px}
@keyframes shimmer{0%{background-position:300% 0}100%{background-position:0 0}}

/* Taymer */
.timer-box{background:linear-gradient(135deg,#312e81,#4c1d95);border-radius:16px;padding:25px;text-align:center;margin:15px 0}
.timer-num{font-size:3.5em;font-weight:900;font-family:'Courier New',monospace;color:#a78bfa;letter-spacing:4px}
.timer-label{font-size:.85em;color:#c4b5fd;margin-top:8px}

/* Merheleler */
.step-done{color:#27ae60;font-weight:600;padding:4px 0}.step-done::before{content:'\\2705 '}
.step-active{color:#e67e22;font-weight:600;padding:4px 0;animation:pulse 1s infinite}.step-active::before{content:'\\23F3 '}
.step-wait{color:#ccc;padding:4px 0}.step-wait::before{content:'\\2B1C '}
@keyframes pulse{0%,100%{opacity:1}50%{opacity:.5}}

/* AI netice */
.ai-result{background:linear-gradient(135deg,#fafafa,#f0f0ff);border-radius:12px;padding:25px;border:1px solid #e0e0e0;line-height:1.8;width:100%;word-wrap:break-word;overflow-wrap:break-word;box-sizing:border-box}
.ai-result h3,.ai-result h4{color:#1a5276;margin-top:15px;border-bottom:1px solid #e8e8e8;padding-bottom:5px}
.ai-result strong{color:#2c3e50}
.meta-card{background:#f8f9fa;border-radius:8px;padding:14px;border:1px solid #e8e8e8;margin-top:12px;width:100%;word-wrap:break-word;overflow-wrap:break-word}
.card,.card-body{overflow:hidden;width:100%}
.meta-card td{padding:4px 10px}.meta-card .lbl{color:#888;font-weight:600;width:80px}
")

# ═══════════════════════════════════════════════════════════════
# UI
# ═══════════════════════════════════════════════════════════════
ui <- page_navbar(
  title = tags$span(tags$strong("Təmir-Tikinti İdarəsi"), " — v4.0"),
  window_title = "TT Admin v4.0",
  theme = bs_theme(version = 5, bootswatch = "flatly", primary = "#1a5276",
                   "navbar-bg" = "#1a1a2e", base_font = font_google("Inter")),
  bg = "#1a1a2e", inverse = TRUE,
  header = tags$head(tags$style(app_css), js_timer),

  # ═══ DASHBOARD ═══
  nav_panel("Dashboard", icon = icon("chart-line"),
    uiOutput("kpi_ui"),
    layout_columns(col_widths = c(7, 5),
      card(card_header(class = "bg-primary text-white", "İqtisadi Zonalar"), DTOutput("z_tbl")),
      card(card_header("Server & Baza"), uiOutput("health_ui"))
    )
  ),

  # ═══ LAYİHƏLƏR ═══
  nav_panel("Layihələr", icon = icon("building"),
    layout_columns(col_widths = c(8, 4),
      card(
        card_header(class = "d-flex justify-content-between align-items-center",
          "Layihələr", actionButton("btn_nl", "+ Yeni Layihə", class = "btn-success btn-sm")),
        layout_columns(col_widths = c(4, 4, 4),
          selectInput("fs", NULL, c("Hamısı" = "hamisi", "İcrada" = "icrada", "Plan" = "planlasdirma",
                      "Dayandırılmış" = "dayandirilmis", "Tamamlanıb" = "tamamlanib"), width = "100%"),
          selectInput("fp", NULL, c("Hamısı" = "hamisi", "Təcili" = "tecili", "Yüksək" = "yuksek", "Orta" = "orta"), width = "100%"),
          actionButton("btn_ref", "Yenilə", class = "btn-outline-primary btn-sm w-100")),
        DTOutput("l_tbl")
      ),
      card(card_header("Layihə Detalları"), uiOutput("l_det"),
           hr(),
           uiOutput("lay_fotolar"),
        hr(),
        div(class = "form-box",
          tags$h6("İcra Faizini Yenilə:"),
          layout_columns(col_widths = c(6, 6),
            numericInput("uicra", NULL, 0, 0, 100, width = "100%"),
            actionButton("btn_ul", "Yenilə", class = "btn-warning w-100 mt-1"))
        )
      )
      ,
      card(
        card_header(class="bg-info text-white", "Büdcə / Ödəniş Daxil Et"),
        layout_columns(col_widths=c(4,4,4),
                       selectInput("od_layihe","Layihə:",NULL,width="100%"),
                       selectInput("od_kat","Kateqoriya:",c("Material","İş haqqı","Nəqliyyat","Digər"),width="100%"),
                       selectInput("od_usul","Ödəmə üsulu:",c("bank","nagd","kart"),width="100%")
        ),
        layout_columns(col_widths=c(4,4,4),
                       numericInput("od_mebleg","Məbləğ (AZN):",0,0,10000000,width="100%"),
                       textInput("od_qeyd","Qeyd:",placeholder="Məs: Podratçıya avans",width="100%"),
                       actionButton("btn_odenis","Ödənişi Qeydə Al",class="btn-info w-100 mt-4 text-white",style="font-weight:700;")
        ),
        DTOutput("odenis_tbl")
      )
      ,
      card(
        card_header(class="bg-danger text-white", "Foto Yüklə — Əvvəl/Sonra Şəkillər"),
        layout_columns(col_widths=c(4,4,4),
                       selectInput("foto_layihe","Layihə:",NULL,width="100%"),
                       selectInput("foto_tipi","Foto Tipi:",c("Əvvəl (təmirdən əvvəl)"="evvel","Sonra (təmirdən sonra)"="sonra","Proses (iş gedişatı)"="proses","Problem (uyğunsuzluq)"="problem","Ümumi"="umumi"),width="100%"),
                       textInput("foto_yukleyen","Yükləyən:",placeholder="Məs: Rəşad Əliyev",width="100%")
        ),
        layout_columns(col_widths=c(6,6),
                       fileInput("foto_fayl","Şəkil seçin:",accept=c("image/jpeg","image/png","image/webp"),width="100%"),
                       textInput("foto_tesvir","Təsvir:",placeholder="Məs: Dam örtüyü sökülmə — şimal tərəf",width="100%")
        ),
        actionButton("btn_foto","Fotonu Yüklə",class="btn-danger w-100 mt-1",style="font-size:1.1em;font-weight:700;"),
        hr(),
        card_header("Son Yüklənən Fotolar"),
        DTOutput("foto_tbl")
      )
    )
  ),

  # ═══ BİNALAR ═══
  nav_panel("Binalar", icon = icon("school"),
    card(card_header("Vəziyyət Statistikası"), uiOutput("b_kpi")),
    layout_columns(col_widths = c(8, 4),
      card(card_header("25 Bina"), DTOutput("b_tbl")),
      card(card_header(class = "bg-success text-white", "+ Yeni Bina Əlavə Et"),
        div(class = "form-box",
          textInput("ba", "Bina Adı:", width = "100%"),
          layout_columns(col_widths = c(6, 6),
            selectInput("breg", "Region:", NULL, width = "100%"),
            selectInput("btip", "Bina Tipi:", NULL, width = "100%")),
          layout_columns(col_widths = c(4, 4, 4),
            numericInput("bmer", "Mərtəbə:", 2, 1, 10, width = "100%"),
            numericInput("botaq", "Otaq:", 20, 1, 200, width = "100%"),
            numericInput("bsahe", "Sahə m²:", 2000, 100, 50000, width = "100%")),
          layout_columns(col_widths = c(4, 4, 4),
            numericInput("btik", "Tikiliş ili:", 2000, 1950, 2026, width = "100%"),
            numericInput("btem", "Son təmir:", 2020, 1950, 2026, width = "100%"),
            selectInput("bvez", "Vəziyyət:", c("ela", "yaxsi", "kafi", "pis", "qezali"), width = "100%")),
          actionButton("btn_sb", "Bina Saxla", class = "btn-success w-100 mt-2"))
      )
    )
  ),

  # ═══ MATERIALLAR ═══
  nav_panel("Materiallar", icon=icon("boxes-stacked"),
            layout_columns(col_widths=c(8,4),
                           card(card_header("Materiallar — Anbar"),
                                selectInput("fmk","Kateqoriya:",c("Hamısı"="","Bağlayıcı","Metal","İnert material","Divar materialı","Santexnika","Elektrik","Örtük","İzolyasiya","Boya","Döşəmə","Daxili material"),width="250px"),
                                DTOutput("m_tbl")),
                           card(
                             card_header(class="bg-warning text-dark","Material Giriş / Çıxış"),
                             div(class="form-box",
                                 selectInput("ah_material","Material seçin:",NULL,width="100%"),
                                 radioButtons("ah_nov","Əməliyyat:",c("Giriş (anbara daxil)"="giris","Çıxış (layihəyə verilir)"="cixis"),inline=TRUE),
                                 numericInput("ah_miqdar","Miqdar:",1,0.1,100000,width="100%"),
                                 conditionalPanel("input.ah_nov=='cixis'",
                                                  selectInput("ah_layihe","Layihə (çıxış üçün):",NULL,width="100%")),
                                 textInput("ah_qeyd","Qeyd:",placeholder="Məs: Qaimə Q-2026-0458",width="100%"),
                                 actionButton("btn_anbar","Əməliyyatı İcra Et",class="btn-warning w-100 mt-2",
                                              style="font-size:1.1em;font-weight:700;")),
                             hr(),
                             card_header("Son Anbar Hərəkətləri"),
                             DTOutput("anbar_tbl")
                           )
            )
  ),

  # ═══ İŞÇİLƏR ═══
  nav_panel("İşçilər", icon = icon("users"),
    layout_columns(col_widths = c(8, 4),
      card(card_header("İşçilər Siyahısı"), DTOutput("i_tbl")),
      card(card_header(class = "bg-success text-white", "+ Yeni İşçi Əlavə Et"),
        div(class = "form-box",
          layout_columns(col_widths = c(6, 6),
            textInput("iad", "Ad:", width = "100%"),
            textInput("isoy", "Soyad:", width = "100%")),
          textInput("iata", "Ata Adı:", width = "100%"),
          layout_columns(col_widths = c(6, 6),
            textInput("itel", "Telefon:", placeholder = "+994501234567", width = "100%"),
            textInput("ieml", "Email:", width = "100%")),
          layout_columns(col_widths = c(6, 6),
            numericInput("imaas", "Maaş (AZN):", 1500, 500, 10000, width = "100%"),
            selectInput("irol", "Rol:", c("operator", "muhendis", "muhasib", "admin"), width = "100%")),
          actionButton("btn_si", "İşçi Saxla", class = "btn-success w-100 mt-2"))
      )
    )
  ),

  # ═══ AI KÖMƏKÇİ ═══
  nav_panel("AI Köməkçi", icon = icon("robot"),
    # Panel eni slider
    sliderInput("ai_w", "AI Panel Eni (Sol sorğu — Sağ cavab):",
                min = 2, max = 8, value = 4, step = 1, width = "100%", ticks = FALSE),
    uiOutput("ai_dynamic_layout")
  ),

  # ═══ REGİONLAR ═══
  nav_panel("Regionlar", icon = icon("map-location-dot"),
    layout_columns(col_widths = c(6, 6),
      card(card_header("77 Region — Tam Siyahı"), DTOutput("r_tbl")),
      card(card_header("İqtisadi Zonalar"), DTOutput("rz_tbl"))
    )
  ),

  nav_spacer(),
  nav_item(tags$span(style = "color:rgba(255,255,255,.5);font-size:.8em;padding:10px;", "ARTI | 2026"))
)

# ═══════════════════════════════════════════════════════════════
# SERVER
# ═══════════════════════════════════════════════════════════════
server <- function(input, output, session) {

  rv <- reactiveValues(ref = 0, ai_res = NULL)

  # ── DATA ────────────────────────────────────────────────────
  sdat <- reactive({ rv$ref; api_get("/statistika") })
  ldat <- reactive({ rv$ref; input$btn_ref
    p <- ""; if(input$fs != "hamisi") p <- paste0("?status=", input$fs)
    api_get(paste0("/layiheler", p)) })
  bdat <- reactive({ rv$ref; api_get("/binalar") })
  mdat <- reactive({ rv$ref; api_get("/materiallar") })
  idat <- reactive({ rv$ref; api_get("/isciler") })
  rdat <- reactive({ rv$ref; api_get("/regions") })
  zdat <- reactive({ rv$ref; api_get("/regions/zonalar") })
  alog <- reactive({ rv$ref; api_get("/ai/loglar") })

  # ── DROPDOWNS ───────────────────────────────────────────────
  observe({
    d <- ldat()
    if (!is.null(d$data) && length(d$data) > 0) {
      ch <- setNames(d$data$kod, paste(d$data$kod, "—", d$data$layihe_adi))
      updateSelectInput(session, "alk", choices = ch)
    }
  })
  observe({
    d <- rdat()
    if (!is.null(d$data) && length(d$data) > 0) {
      ch <- setNames(d$data$id, paste(d$data$id, "—", d$data$name))
      updateSelectInput(session, "breg", choices = ch)
    }
  })
  observe({
    ch <- setNames(1:12, c("Ümumtəhsil məktəbi", "Lisey", "Gimnaziya", "Bağça", "Texnikum",
                            "Peşə məktəbi", "Universitet", "İnzibati", "İdman zalı", "Yataqxana", "Kitabxana", "Lab"))
    updateSelectInput(session, "btip", choices = ch)
  })

  # ═══ AI DİNAMİK LAYOUT ═══
  output$ai_dynamic_layout <- renderUI({
    lw <- input$ai_w
    rw <- 12 - lw

    layout_columns(col_widths = c(lw, rw),
      # ── SOL: SORĞU PANELİ ──
      card(
        card_header(class = "text-white", style = "background:linear-gradient(135deg,#5b21b6,#7c3aed);",
          tags$span(icon("brain"), " Claude AI Sorğu Paneli")),
        radioButtons("am", tags$strong("Sorğu Növü:"),
          c("Layihə Analizi" = "layihe", "Respublika Hesabatı" = "hesabat", "Sərbəst Sual" = "sual"), width = "100%"),
        conditionalPanel("input.am == 'layihe'",
          selectInput("alk", "Layihə seçin:", NULL, width = "100%")),
        conditionalPanel("input.am == 'sual'",
          textAreaInput("ast", "Sualınızı yazın:", rows = 5, width = "100%",
            placeholder = "Məs: Büdcə aşımı riski olan layihələri analiz et..."),
          tags$div(class = "mb-3",
            tags$small(class = "text-muted fw-bold", "Nümunə suallar (basın — avtomatik yazılır):"),
            actionLink("sq1", "1. Büdcə aşımı riski analizi", class = "d-block small text-primary"),
            actionLink("sq2", "2. Qəzalı binaların siyahısı və təmir planı", class = "d-block small text-primary"),
            actionLink("sq3", "3. Kadr ehtiyacı qiymətləndirməsi", class = "d-block small text-primary"),
            actionLink("sq4", "4. 2026-2030 strateji plan", class = "d-block small text-primary"),
            actionLink("sq5", "5. 3 aylıq material proqnozu", class = "d-block small text-primary"),
            actionLink("sq6", "6. Həftəlik yekun hesabat", class = "d-block small text-primary")
          )
        ),
        actionButton("btn_ai", tags$span(icon("paper-plane"), " AI-ya Göndər"),
          class = "btn-lg w-100 mt-2 text-white",
          style = "background:linear-gradient(135deg,#5b21b6,#7c3aed);border:none;font-size:1.1em;"),
        hr(),
        uiOutput("ai_meta"),
        hr(),
        card(card_header("Son AI Sorğuları"), DTOutput("ai_log"))
      ),

      # ── SAĞ: CAVAB PANELİ ──
      card(
        card_header(class = "text-white", style = "background:linear-gradient(135deg,#1e1b4b,#312e81);",
          tags$span(icon("comment-dots"), " AI Cavabı")),

        # Gözləmə paneli (JS ilə idarə olunur)
        div(id = "ai_waiting_box", style = "display:none; padding:30px; text-align:center;",
          tags$div(class = "ai-wave", tags$span(), tags$span(), tags$span(), tags$span()),
          div(id = "ai_timer_box", class = "timer-box",
            div(id = "ai_timer_display", class = "timer-num", "00:00"),
            div(class = "timer-label", "keçən vaxt")),
          tags$div(class = "ai-bar", tags$div(class = "fill")),
          tags$div(style = "text-align:left; margin:15px 20px;",
            tags$div(id = "step1", class = "step-wait", "Sorğu göndərildi"),
            tags$div(id = "step2", class = "step-wait", "Bazadan məlumat toplanır"),
            tags$div(id = "step3", class = "step-wait", "Claude AI analiz edir"),
            tags$div(id = "step4", class = "step-wait", "Cavab hazırlanır")),
          tags$p(class = "text-muted", "Adətən 15-30 saniyə çəkir")
        ),

        # Nəticə paneli
        div(id = "ai_result_box", uiOutput("ai_out"))
      )
    )
  })

  # ── NÜMUNƏ SUALLAR ─────────────────────────────────────────
  observeEvent(input$sq1, updateTextAreaInput(session, "ast",
    value = "Büdcə aşımı riski olan layihələri müəyyən et. Hər biri üçün aşım səbəbini təxmin et və qarşısının alınması üçün tövsiyə ver."))
  observeEvent(input$sq2, updateTextAreaInput(session, "ast",
    value = "Qəzalı və pis vəziyyətdə olan binaları siyahıla. Hər biri üçün təcililik dərəcəsi və təxmini təmir büdcəsi təklif et."))
  observeEvent(input$sq3, updateTextAreaInput(session, "ast",
    value = "Kadr ehtiyacını qiymətləndir. Cari layihə həcminə görə neçə əlavə mühəndis, operator, mühasib lazımdır?"))
  observeEvent(input$sq4, updateTextAreaInput(session, "ast",
    value = "5 illik strateji plan hazırla. 2026-2030 üçün hər il neçə məktəb təmir olunmalı, nə qədər büdcə ayrılmalı, hansı regionlar prioritetdir?"))
  observeEvent(input$sq5, updateTextAreaInput(session, "ast",
    value = "Növbəti 3 ay üçün material proqnozu hazırla. İcradakı layihələrə əsasən hansı materialdan nə qədər lazım olacaq?"))
  observeEvent(input$sq6, updateTextAreaInput(session, "ast",
    value = "Bu həftənin yekun hesabatını hazırla. Bütün layihələrin vəziyyəti, büdcə istifadəsi, problemlər və tövsiyələr daxil olsun."))

  # ═══ AI GÖNDƏR ═══
  observeEvent(input$btn_ai, {
    # JS taymer başlat
    session$sendCustomMessage("startTimer", list())

    # API sorğusu (bloklayadır — amma JS taymer client-side işləyir!)
    r <- NULL
    if (input$am == "layihe") {
      r <- api_post("/ai/layihe-analiz", list(kod = input$alk))
    } else if (input$am == "hesabat") {
      r <- api_post("/ai/hesabat", list())
    } else {
      if (nchar(input$ast) < 5) {
        showNotification("Sual yazın!", type = "warning")
        session$sendCustomMessage("stopTimer", list())
        return()
      }
      r <- api_post("/ai/sual", list(sual = input$ast))
    }

    # Taymer dayandır
    session$sendCustomMessage("stopTimer", list())
    rv$ai_res <- r
    rv$ref <- rv$ref + 1
  })

  # ═══ AI NƏTİCƏ ═══
  output$ai_out <- renderUI({
    r <- rv$ai_res

    if (is.null(r)) {
      return(tags$div(style = "padding:60px; text-align:center;",
        tags$div(style = "font-size:4em; opacity:.2;", "🧠"),
        tags$h4(class = "text-muted mt-3", "AI Köməkçi Hazırdır"),
        tags$p(class = "text-muted", "Soldan sorğu növünü seçin və göndərin."),
        tags$hr(),
        tags$div(class = "text-start mx-4",
          tags$p(tags$strong("Nə soruşa bilərsiniz?")),
          tags$ul(
            tags$li("Layihə analizi — güclü/zəif tərəflər, risklər, tövsiyələr"),
            tags$li("Respublika hesabatı — bütün Azərbaycan üzrə yekun"),
            tags$li("Büdcə, material, kadr, zona — istənilən sual"),
            tags$li("Strateji plan, proqnoz, optimallaşdırma")),
          tags$p(class = "text-muted small", "Hər sorğu ~1,500 token ≈ 0.014 USD ≈ 2.3 qəpik"))))
    }

    if (isTRUE(r$status == "error")) {
      return(div(class = "alert alert-danger m-3", tags$strong("Xəta: "), r$message))
    }

    d <- r$data
    cv <- d$ai_analiz
    if (is.null(cv)) cv <- d$ai_hesabat
    if (is.null(cv)) cv <- d$cavab
    if (is.null(cv)) cv <- "Cavab alınmadı"

    # Markdown → HTML
    h <- cv
    h <- gsub("### ", "<h4 style='color:#5b21b6;margin-top:16px;border-bottom:1px solid #e0e0e0;padding-bottom:4px;'>", h)
    h <- gsub("## ", "<h3 style='color:#1a5276;margin-top:20px;border-bottom:2px solid #e0e0e0;padding-bottom:5px;'>", h)
    h <- gsub("\\*\\*(.+?)\\*\\*", "<strong>\\1</strong>", h)
    h <- gsub("\n- ", "<br>&bull; ", h)
    h <- gsub("\n\\d+\\.\\s?", "<br>&#x1F4CC; ", h)
    h <- gsub("\n", "<br>", h)

    sec <- if (!is.null(d$muddet_ms)) round(d$muddet_ms / 1000, 1) else "?"
    tok <- d$tokenler
    if (is.null(tok)) tok <- 0

    tags$div(
      tags$div(class = "alert alert-success mb-3",
        tags$strong("Cavab hazırdır! "),
        paste0(sec, " saniyə | ", format(tok, big.mark = " "), " token | ", tok_cost(tok))),
      tags$div(class = "ai-result", HTML(h)),
      if (!is.null(d$layihe)) {
        tags$div(class = "meta-card",
          tags$table(style = "width:100%;",
            tags$tr(tags$td(class = "lbl", "Layihə:"), tags$td(paste(d$layihe$kod, "—", d$layihe$ad))),
            tags$tr(tags$td(class = "lbl", "Region:"), tags$td(d$layihe$region)),
            tags$tr(tags$td(class = "lbl", "İcra:"), tags$td(paste0(d$layihe$icra, "%"))),
            tags$tr(tags$td(class = "lbl", "Büdcə:"), tags$td(d$layihe$budje))))
      }
    )
  })

  # AI META
  output$ai_meta <- renderUI({
    r <- rv$ai_res
    if (is.null(r) || isTRUE(r$status == "error")) return(NULL)
    d <- r$data
    tk <- d$tokenler; if (is.null(tk)) tk <- 0
    ms <- d$muddet_ms; if (is.null(ms)) ms <- 0
    md <- d$model; if (is.null(md)) md <- "?"
    div(class = "meta-card",
      tags$table(style = "width:100%;",
        tags$tr(tags$td(class = "lbl", icon("microchip"), " Model:"), tags$td(md)),
        tags$tr(tags$td(class = "lbl", icon("coins"), " Token:"), tags$td(tags$strong(format(tk, big.mark = " ")))),
        tags$tr(tags$td(class = "lbl", icon("clock"), " Müddət:"), tags$td(paste0(round(ms / 1000, 1), " saniyə"))),
        tags$tr(tags$td(class = "lbl", icon("money-bill"), " Qiymət:"), tags$td(tags$strong(tok_cost(tk))))))
  })

  output$ai_log <- renderDT({
    d <- alog()
    if (is.null(d$data) || length(d$data) == 0) return(NULL)
    df <- d$data[, c("modul", "sorgu", "model", "token_sayi", "muddet_ms", "ugurlu")]
    df$muddet_ms <- paste0(round(as.numeric(df$muddet_ms) / 1000, 1), "s")
    df$token_sayi <- format(as.numeric(df$token_sayi), big.mark = " ")
    names(df) <- c("Modul", "Sorğu", "Model", "Token", "Müd.", "OK")
    datatable(df, options = list(pageLength = 5, dom = 'tp', ordering = FALSE), rownames = FALSE, class = "table-sm")
  })

  # ═══ DASHBOARD ═══
  output$kpi_ui <- renderUI({
    d <- sdat(); if (is.null(d$kpi)) return(div(class = "alert alert-danger", "API bağlantı xətası!")); k <- d$kpi
    tags$div(class = "row g-3 mb-3",
      tags$div(class = "col", div(class = "kpi-box", style = "border-color:#1a73e8;",
        div(class = "kpi-num", style = "color:#1a73e8;", k$layihe_sayi), div(class = "kpi-label", "Layihə"), div(class = "kpi-sub", paste(k$icrada, "icrada")))),
      tags$div(class = "col", div(class = "kpi-box", style = "border-color:#0d904f;",
        div(class = "kpi-num", style = "color:#0d904f;font-size:1.4em;", fmt(k$umumi_budce)), div(class = "kpi-label", "Büdcə"), div(class = "kpi-sub", paste("Xərc:", fmt(k$umumi_xerc))))),
      tags$div(class = "col", div(class = "kpi-box", style = "border-color:#e67e22;",
        div(class = "kpi-num", style = "color:#e67e22;", paste0(k$orta_icra, "%")), div(class = "kpi-label", "Orta İcra"))),
      tags$div(class = "col", div(class = "kpi-box", style = "border-color:#e74c3c;",
        div(class = "kpi-num", style = "color:#e74c3c;", k$budje_ashimi), div(class = "kpi-label", "Büdcə Aşımı"))),
      tags$div(class = "col", div(class = "kpi-box", style = "border-color:#8e44ad;",
        div(class = "kpi-num", style = "color:#8e44ad;font-size:1.2em;", paste(k$region_sayi, "/", k$isci_sayi, "/", k$material_sayi)),
        div(class = "kpi-label", "Region / İşçi / Material"))))
  })

  output$z_tbl <- renderDT({
    d <- sdat(); if (is.null(d$zonalar) || length(d$zonalar) == 0) return(NULL)
    df <- as.data.frame(d$zonalar)
    df$umumi_budce <- fmt(df$umumi_budce); df$umumi_xerc <- fmt(df$umumi_xerc); df$orta_icra_faizi <- paste0(df$orta_icra_faizi, "%")
    names(df) <- c("Zona", "Layihə", "Region", "Büdcə", "Xərc", "İcra %", "İcrada", "Aşım")
    datatable(df, options = list(dom = 't', pageLength = 15), rownames = FALSE, class = "table-sm")
  })

  output$health_ui <- renderUI({
    h <- api_get("/health")
    if (h$status == "ok") div(class = "alert alert-success", tags$strong("Server OK — "), h$database,
      tags$br(), tags$small("77 region, 25 bina, 15 layihə, 40 material, 15 işçi"))
    else div(class = "alert alert-danger", "API cavab vermir: ", h$message)
  })

  # ═══ LAYİHƏLƏR ═══
  output$l_tbl <- renderDT({
    d <- ldat(); if (is.null(d$data) || length(d$data) == 0) return(NULL)
    df <- d$data[, c("kod", "layihe_adi", "region", "status", "prioritet", "plan_budce", "faktiki_xerc", "icra_faizi", "budje_veziyyeti")]
    df$plan_budce <- fmt(df$plan_budce); df$faktiki_xerc <- fmt(df$faktiki_xerc); df$icra_faizi <- paste0(df$icra_faizi, "%")
    names(df) <- c("Kod", "Layihə", "Region", "Status", "Prior", "Büdcə", "Xərc", "İcra", "Büdcə Vəz.")
    datatable(df, selection = "single", options = list(pageLength = 20, dom = 'ftip'), rownames = FALSE, class = "table-sm table-hover")
  })

  output$l_det <- renderUI({
    s <- input$l_tbl_rows_selected; if (is.null(s)) return(div(class = "text-muted p-3", "Cədvəldən layihə seçin"))
    d <- ldat(); k <- d$data$kod[s]; det <- api_get(paste0("/layiheler/", k))
    if (is.null(det$data)) return(NULL); dl <- det$data
    tags$div(
      tags$h5(class = "text-primary fw-bold", paste(dl$kod, "—", dl$layihe_adi)),
      tags$table(class = "table table-sm",
        tags$tr(tags$td(tags$strong("Region:")), tags$td(paste(dl$region, "/", dl$zona))),
        tags$tr(tags$td(tags$strong("Status:")), tags$td(dl$status)),
        tags$tr(tags$td(tags$strong("Büdcə:")), tags$td(fmt(dl$plan_budce))),
        tags$tr(tags$td(tags$strong("Xərc:")), tags$td(fmt(dl$faktiki_xerc))),
        tags$tr(tags$td(tags$strong("İcra:")), tags$td(paste0(dl$icra_faizi, "%")))),
      if (!is.null(dl$merheleler) && length(dl$merheleler) > 0) {
        tags$div(tags$h6("Mərhələlər:"), tags$ul(
          lapply(1:nrow(dl$merheleler), function(i) {
            m <- dl$merheleler[i, ]
            tags$li(paste0(m$sira_no, ". ", m$ad, " — ", m$icra_faizi, "% (", m$status, ")"))
          })))
      }
    )
  })

  observeEvent(input$btn_ul, {
    s <- input$l_tbl_rows_selected
    if (is.null(s)) { showNotification("Əvvəlcə layihə seçin!", type = "warning"); return() }
    k <- ldat()$data$kod[s]
    r <- api_put(paste0("/layiheler/", k), list(icra_faizi = input$uicra))
    if (isTRUE(r$status == "ok")) { showNotification(paste(k, "yeniləndi!"), type = "message"); rv$ref <- rv$ref + 1 }
    else showNotification(paste("Xəta:", r$message), type = "error")
  })
  # ═══ LAYİHƏ FOTOLARI ═══
  output$lay_fotolar <- renderUI({
    s <- input$l_tbl_rows_selected
    if(is.null(s)) return(NULL)
    d <- ldat(); kod <- d$data$kod[s]
    
    fotos <- tryCatch({
      r <- GET(paste0(API_URL, "/fotolar/layihe/", kod), timeout(10))
      fromJSON(content(r, "text", encoding="UTF-8"), flatten=TRUE)
    }, error=function(e) list(status="error"))
    
    if(is.null(fotos$data) || length(fotos$data)==0) {
      return(div(class="text-muted p-2", paste(kod, "— bu layihəyə foto yüklənməyib")))
    }
    
    foto_list <- fotos$data
    server_url <- gsub("/api$", "", API_URL)
    
    tags$div(
      tags$h6(paste("Fotolar (", nrow(foto_list), ")")),
      lapply(1:nrow(foto_list), function(i) {
        f <- foto_list[i,]
        tags$div(style="background:#f8f9fa;border-radius:8px;padding:12px;margin:8px 0;border:1px solid #e0e0e0;",
                 tags$a(href=paste0(server_url, f$fayl_yolu), target="_blank",
                        tags$img(src=paste0(server_url, f$fayl_yolu), style="width:100%;max-height:250px;object-fit:cover;border-radius:6px;cursor:pointer;")
                 ),
                 tags$div(style="margin-top:8px;font-size:0.85em;",
                          tags$span(class="badge bg-primary", f$foto_tipi),
                          tags$span(style="color:#888;margin-left:8px;", substr(f$tarix, 1, 16)),
                          if(!is.null(f$yukleyen) && nchar(f$yukleyen)>0 && f$yukleyen != "anonim")
                            tags$span(style="color:#888;margin-left:8px;", paste("—", f$yukleyen)),
                          if(!is.null(f$tesvir) && nchar(f$tesvir)>0)
                            tags$p(style="margin-top:5px;color:#555;", f$tesvir)
                 )
        )
      })
    )
  })
  observeEvent(input$btn_nl, {
    showModal(modalDialog(title = "Yeni Layihə Yaradın",
      textInput("nlk", "Layihə Kodu:", placeholder = "LY-2026-016", width = "100%"),
      textInput("nla", "Layihə Adı:", width = "100%"),
      selectInput("nlr", "Region:", NULL, width = "100%"),
      selectInput("nln", "Növ:", c("cari_temir", "esasli_temir", "yenidenqurma", "yeni_tikinti"), width = "100%"),
      selectInput("nlp", "Prioritet:", c("orta", "yuksek", "tecili", "asagi"), width = "100%"),
      numericInput("nlb", "Plan Büdcə (AZN):", 100000, 0, 100000000, width = "100%"),
      footer = tagList(actionButton("btn_sl", "Saxla", class = "btn-success"), modalButton("Bağla"))))
    d <- rdat()
    if (!is.null(d$data)) {
      ch <- setNames(d$data$id, paste(d$data$id, "—", d$data$name))
      updateSelectInput(session, "nlr", choices = ch)
    }
  })

  observeEvent(input$btn_sl, {
    r <- api_post("/layiheler", list(kod = input$nlk, ad = input$nla, region_id = as.integer(input$nlr),
                                      nov = input$nln, prioritet = input$nlp, plan_budce = input$nlb))
    removeModal()
    if (isTRUE(r$status == "ok")) { showNotification("Layihə yaradıldı!", type = "message"); rv$ref <- rv$ref + 1 }
    else showNotification(paste("Xəta:", r$message), type = "error")
  })

  # ═══ BİNALAR ═══
  output$b_kpi <- renderUI({
    d <- bdat(); if (is.null(d$statistika)) return(NULL); s <- d$statistika
    tags$div(class = "row g-3",
      tags$div(class = "col", div(class = "kpi-box", style = "border-color:#27ae60;", div(class = "kpi-num", style = "color:#27ae60;", s$ela), div(class = "kpi-label", "Əla"))),
      tags$div(class = "col", div(class = "kpi-box", style = "border-color:#2980b9;", div(class = "kpi-num", style = "color:#2980b9;", s$yaxsi), div(class = "kpi-label", "Yaxşı"))),
      tags$div(class = "col", div(class = "kpi-box", style = "border-color:#f39c12;", div(class = "kpi-num", style = "color:#f39c12;", s$kafi), div(class = "kpi-label", "Kafi"))),
      tags$div(class = "col", div(class = "kpi-box", style = "border-color:#e74c3c;", div(class = "kpi-num", style = "color:#e74c3c;", s$pis), div(class = "kpi-label", "Pis"))),
      tags$div(class = "col", div(class = "kpi-box", style = "border-color:#2c3e50;", div(class = "kpi-num", style = "color:#2c3e50;", s$qezali), div(class = "kpi-label", "Qəzalı"))))
  })

  output$b_tbl <- renderDT({
    d <- bdat(); if (is.null(d$data) || length(d$data) == 0) return(NULL)
    df <- d$data[, c("ad", "region", "bina_tipi", "mertebe_sayi", "otaq_sayi", "sahe", "tikilme_ili", "son_temir_ili", "veziyyet")]
    names(df) <- c("Bina", "Region", "Tip", "Mərt.", "Otaq", "Sahə", "Tikiliş", "Son Təmir", "Vəziyyət")
    datatable(df, options = list(pageLength = 30, dom = 'ftip'), rownames = FALSE, class = "table-sm table-hover") %>%
      formatStyle("Vəziyyət",
        backgroundColor = styleEqual(c("ela", "yaxsi", "kafi", "pis", "qezali"), c("#d4edda", "#cce5ff", "#fff3cd", "#f8d7da", "#dc3545")),
        color = styleEqual("qezali", "white"))
  })

  observeEvent(input$btn_sb, {
    if(nchar(input$ba) < 3) { showNotification("Bina adı yazın!", type="warning"); return() }
    r <- api_post("/binalar", list(
      ad = input$ba,
      region_id = as.integer(input$breg),
      bina_tipi_id = as.integer(input$btip),
      mertebe_sayi = input$bmer,
      otaq_sayi = input$botaq,
      sahe = input$bsahe,
      tikilme_ili = input$btik,
      son_temir_ili = input$btem,
      veziyyet = input$bvez
    ))
    if(isTRUE(r$status=="ok")) {
      showNotification(paste("Bina əlavə olundu:", input$ba), type="message", duration=5)
      updateTextInput(session, "ba", value="")
      rv$ref <- rv$ref + 1
    } else {
      showNotification(paste("Xəta:", r$message), type="error", duration=8)
    }
  })

  
  # ═══ MATERIALLAR + ANBAR ═══
  output$m_tbl <- renderDT({
    d <- mdat(); if(is.null(d$data)||length(d$data)==0) return(NULL)
    df <- d$data
    if(nchar(input$fmk)>0) df <- df[df$kateqoriya==input$fmk,]
    df <- df[, c("ad","kod","kateqoriya","olcu_vahidi","vahid_qiymeti","cari_miqdar","min_ehtiyat","veziyyet","ehtiyat_faizi")]
    df$vahid_qiymeti <- paste0(df$vahid_qiymeti," AZN"); df$ehtiyat_faizi <- paste0(df$ehtiyat_faizi,"%")
    names(df) <- c("Material","Kod","Kateq.","Vahid","Qiymət","Mövcud","Min","Vəziyyət","Eht%")
    datatable(df, options=list(pageLength=50, dom='ftip'), rownames=FALSE, class="table-sm table-hover") %>%
      formatStyle("Vəziyyət", backgroundColor=styleEqual(c("Normal","DİQQƏT","KRİTİK"),c("#d4edda","#fff3cd","#f8d7da")))
  })
  
  # Material dropdown yüklə
  # Material dropdown yüklə
  observe({
    d <- mdat()
    if(!is.null(d$data) && is.data.frame(d$data) && nrow(d$data)>0) {
      ch <- setNames(d$data$kod, paste(d$data$kod, "—", d$data$ad, "(mövcud:", d$data$cari_miqdar, d$data$olcu_vahidi, ")"))
      updateSelectInput(session, "ah_material", choices=ch)
    }
  })
  
  # Layihə dropdown (çıxış üçün)
  observe({
    d <- ldat()
    if(!is.null(d$data) && length(d$data)>0) {
      ch <- setNames(d$data$id, paste(d$data$kod, "—", d$data$layihe_adi))
      updateSelectInput(session, "ah_layihe", choices=ch)
    }
  })
  
  # Anbar əməliyyatı
  observeEvent(input$btn_anbar, {
    if(input$ah_miqdar <= 0) { showNotification("Miqdar 0-dan böyük olmalıdır!", type="warning"); return() }
    body <- list(
      material_kod = input$ah_material,
      nov = input$ah_nov,
      miqdar = input$ah_miqdar,
      qeyd = input$ah_qeyd
    )
    if(input$ah_nov == "cixis" && !is.null(input$ah_layihe)) {
      body$layihe_kod <- input$ah_layihe
    }
    r <- api_post("/anbar", body)
    if(isTRUE(r$status=="ok")) {
      nov_text <- ifelse(input$ah_nov=="giris", "DAXIL EDİLDİ", "ÇIXARILDI")
      showNotification(paste("Material", nov_text, "-", input$ah_miqdar, "vahid"), type="message", duration=5)
      rv$ref <- rv$ref + 1
    } else {
      showNotification(paste("Xəta:", r$message), type="error", duration=8)
    }
  })
  
  # Anbar tarixçəsi
  anbar_data <- reactive({ rv$ref; api_get("/anbar") })
  
  output$anbar_tbl <- renderDT({
    d <- anbar_data(); if(is.null(d$data)||length(d$data)==0) return(NULL)
    df <- d$data[, c("material","nov","miqdar","umumi_mebleg","qeyd","tarix")]
    df$umumi_mebleg <- paste0(round(as.numeric(df$umumi_mebleg),2)," AZN")
    df$nov <- ifelse(df$nov=="giris", "GIRIŞ", "ÇIXIŞ")
    df$tarix <- substr(df$tarix, 1, 16)
    names(df) <- c("Material","Növ","Miqdar","Məbləğ","Qeyd","Tarix")
    datatable(df, options=list(pageLength=10, dom='tp', ordering=FALSE), rownames=FALSE, class="table-sm") %>%
      formatStyle("Növ", backgroundColor=styleEqual(c("GIRIŞ","ÇIXIŞ"), c("#d4edda","#fff3cd")))
  })

  # ═══ İŞÇİLƏR ═══
  output$i_tbl <- renderDT({
    d <- idat(); if (is.null(d$data) || length(d$data) == 0) return(NULL)
    df <- d$data[, c("ad", "soyad", "rol", "maas", "status", "telefon", "email")]
    df$maas <- paste0(df$maas, " AZN")
    names(df) <- c("Ad", "Soyad", "Rol", "Maaş", "Status", "Telefon", "Email")
    datatable(df, options = list(pageLength = 20, dom = 'ftip'), rownames = FALSE, class = "table-sm table-hover")
  })

  observeEvent(input$btn_si, {
    if (nchar(input$iad) < 2 || nchar(input$isoy) < 2) { showNotification("Ad və Soyad yazın!", type = "warning"); return() }
    r <- api_post("/isciler", list(ad = input$iad, soyad = input$isoy, ata_adi = input$iata,
                                    telefon = input$itel, email = input$ieml, maas = input$imaas, rol = input$irol))
    if (isTRUE(r$status == "ok")) {
      showNotification(paste(input$iad, input$isoy, "əlavə edildi!"), type = "message")
      updateTextInput(session, "iad", value = ""); updateTextInput(session, "isoy", value = "")
      rv$ref <- rv$ref + 1
    } else showNotification(paste("Xəta:", r$message), type = "error")
  })
  # ═══ ÖDƏNİŞ ═══
  observe({
    d <- ldat()
    if(!is.null(d$data) && is.data.frame(d$data) && nrow(d$data)>0) {
      ch <- setNames(d$data$kod, paste(d$data$kod, "—", d$data$layihe_adi))
      updateSelectInput(session, "od_layihe", choices=ch)
    }
  })
  
  observeEvent(input$btn_odenis, {
    if(input$od_mebleg <= 0) { showNotification("Məbləğ yazın!", type="warning"); return() }
    r <- api_post("/odenisler", list(
      layihe_kod = input$od_layihe,
      mebleg = input$od_mebleg,
      kateqoriya = input$od_kat,
      odeme_usulu = input$od_usul,
      qeyd = input$od_qeyd
    ))
    if(isTRUE(r$status=="ok")) {
      showNotification(r$message, type="message", duration=5)
      updateNumericInput(session, "od_mebleg", value=0)
      updateTextInput(session, "od_qeyd", value="")
      rv$ref <- rv$ref + 1
    } else {
      showNotification(paste("Xəta:", r$message), type="error", duration=8)
    }
  })
  
  odenis_data <- reactive({ rv$ref; api_get(paste0("/odenisler/layihe/", input$od_layihe)) })
  
  output$odenis_tbl <- renderDT({
    d <- odenis_data()
    if(is.null(d$odenisler) || length(d$odenisler)==0) return(NULL)
    df <- d$odenisler[, c("mebleg","kateqoriya","odeme_usulu","qeyd","tarix")]
    df$mebleg <- paste0(df$mebleg, " AZN")
    df$tarix <- substr(df$tarix, 1, 16)
    names(df) <- c("Məbləğ","Kateqoriya","Üsul","Qeyd","Tarix")
    datatable(df, options=list(pageLength=10, dom='tp', ordering=FALSE), rownames=FALSE, class="table-sm")
  })
  # ═══ FOTO YÜKLƏMƏ ═══
  observe({
    d <- ldat()
    if(!is.null(d$data) && is.data.frame(d$data) && nrow(d$data)>0) {
      ch <- setNames(d$data$kod, paste(d$data$kod, "—", d$data$layihe_adi))
      updateSelectInput(session, "foto_layihe", choices=ch)
    }
  })
  
  observeEvent(input$btn_foto, {
    if(is.null(input$foto_fayl)) { showNotification("Şəkil seçin!", type="warning"); return() }
    
    fayl <- input$foto_fayl
    r <- tryCatch({
      resp <- POST(
        paste0(API_URL, "/fotolar"),
        body = list(
          foto = upload_file(fayl$datapath, type = fayl$type),
          layihe_kod = input$foto_layihe,
          foto_tipi = input$foto_tipi,
          tesvir = input$foto_tesvir,
          yukleyen = input$foto_yukleyen
        ),
        encode = "multipart",
        timeout(60)
      )
      fromJSON(content(resp, "text", encoding="UTF-8"), flatten=TRUE)
    }, error = function(e) list(status="error", message=e$message))
    
    if(isTRUE(r$status=="ok")) {
      showNotification(paste("Foto yükləndi:", fayl$name), type="message", duration=5)
      rv$ref <- rv$ref + 1
    } else {
      showNotification(paste("Xəta:", r$message), type="error", duration=8)
    }
  })
  
  foto_data <- reactive({ rv$ref; api_get("/fotolar") })
  
  output$foto_tbl <- renderDT({
    d <- foto_data(); if(is.null(d$data) || length(d$data)==0) return(NULL)
    df <- d$data[, c("fayl_adi","layihe_kodu","foto_tipi","tesvir","yukleyen","tarix")]
    df$tarix <- substr(df$tarix, 1, 16)
    names(df) <- c("Fayl","Layihə","Tip","Təsvir","Yükləyən","Tarix")
    datatable(df, options=list(pageLength=10, dom='tp', ordering=FALSE), rownames=FALSE, class="table-sm")
  })
  # ═══ REGİONLAR ═══
  output$r_tbl <- renderDT({
    d <- rdat(); if (is.null(d$data) || length(d$data) == 0) return(NULL)
    df <- d$data[, c("id", "name", "region_type", "iqtisadi_zone")]
    names(df) <- c("ID", "Region", "Tip", "İqtisadi Zona")
    datatable(df, options = list(pageLength = 20, dom = 'ftip'), rownames = FALSE, class = "table-sm table-hover", filter = "top")
  })

  output$rz_tbl <- renderDT({
    d <- zdat(); if (is.null(d$data) || length(d$data) == 0) return(NULL)
    df <- d$data; names(df) <- c("Zona", "Region Sayı", "Regionlar")
    datatable(df, options = list(pageLength = 15, dom = 't'), rownames = FALSE, class = "table-sm")
  })
}

#shinyApp(ui = ui, server = server)
shinyApp(ui = ui, server = server, options = list(host = "0.0.0.0", port = 4000))