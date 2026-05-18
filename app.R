# ─── AUTO-INSTALL PACKAGES ───────────────────────────────────────────────────
required_packages <- c("shiny", "readxl", "openxlsx", "DT", "shinythemes", "shinyjs")
new_packages <- required_packages[!(required_packages %in% installed.packages()[, "Package"])]
if (length(new_packages) > 0) {
  message("Menginstal paket yang belum ada: ", paste(new_packages, collapse = ", "))
  install.packages(new_packages, repos = "https://cloud.r-project.org")
}

library(shiny)
library(readxl)
library(openxlsx)
library(DT)
library(shinythemes)
library(shinyjs)

# ─── UI ──────────────────────────────────────────────────────────────────────
ui <- fluidPage(
  useShinyjs(),
  theme = shinytheme("flatly"),
  tags$head(
    tags$style(HTML("
      @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=JetBrains+Mono:wght@400;500&display=swap');

      * { box-sizing: border-box; }

      body {
        font-family: 'Plus Jakarta Sans', sans-serif;
        background: #f0f4f8;
        color: #1e293b;
        margin: 0;
      }

      /* ── HEADER ── */
      .app-header {
        background: linear-gradient(135deg, #1e3a5f 0%, #2563eb 60%, #06b6d4 100%);
        color: white;
        padding: 28px 40px 22px;
        margin-bottom: 32px;
        box-shadow: 0 4px 24px rgba(37,99,235,.25);
        position: relative;
        overflow: hidden;
      }
      .app-header::before {
        content: '';
        position: absolute; inset: 0;
        background: repeating-linear-gradient(
          45deg, transparent, transparent 40px,
          rgba(255,255,255,.03) 40px, rgba(255,255,255,.03) 80px
        );
        pointer-events: none;
      }
      .app-title   { font-size: 26px; font-weight: 800; letter-spacing: -.5px; margin: 0 0 4px; }
      .app-subtitle{ font-size: 13px; opacity: .75; margin: 0; font-weight: 400; }

      /* ── CARDS ── */
      .card {
        background: #fff;
        border-radius: 16px;
        box-shadow: 0 2px 12px rgba(0,0,0,.07);
        padding: 24px 28px;
        margin-bottom: 24px;
        border: 1px solid #e2e8f0;
        transition: box-shadow .2s;
      }
      .card:hover { box-shadow: 0 6px 24px rgba(0,0,0,.10); }

      .card-title {
        font-size: 15px; font-weight: 700;
        color: #1e3a5f; letter-spacing: -.2px;
        border-left: 4px solid #2563eb;
        padding-left: 10px; margin: 0 0 18px;
      }

      /* ── STEP BADGE ── */
      .step-badge {
        display: inline-flex; align-items: center; justify-content: center;
        width: 26px; height: 26px;
        background: #2563eb; color: white;
        border-radius: 50%; font-size: 12px; font-weight: 700;
        margin-right: 8px; flex-shrink: 0;
      }
      .card-title-row {
        display: flex; align-items: center; margin-bottom: 18px;
      }
      .card-title-row .card-title { margin: 0; border: none; padding: 0; }

      /* ── FORM CONTROLS ── */
      label { font-size: 13px; font-weight: 600; color: #374151; margin-bottom: 5px; display: block; }

      .form-control, .selectize-input {
        border-radius: 9px !important;
        border: 1.5px solid #d1d5db !important;
        font-size: 13px !important;
        padding: 8px 12px !important;
        transition: border-color .2s, box-shadow .2s !important;
      }
      .form-control:focus, .selectize-input.focus {
        border-color: #2563eb !important;
        box-shadow: 0 0 0 3px rgba(37,99,235,.12) !important;
        outline: none !important;
      }

      textarea.form-control { font-family: 'JetBrains Mono', monospace; font-size: 12px !important; line-height: 1.6; }

      /* ── BUTTONS ── */
      .btn-primary {
        background: linear-gradient(135deg,#2563eb,#1d4ed8) !important;
        border: none !important; border-radius: 10px !important;
        font-weight: 700 !important; font-size: 13px !important;
        padding: 10px 22px !important; color: #fff !important;
        box-shadow: 0 3px 10px rgba(37,99,235,.30) !important;
        transition: transform .15s, box-shadow .15s !important;
        letter-spacing: .2px;
      }
      .btn-primary:hover { transform: translateY(-1px) !important; box-shadow: 0 6px 18px rgba(37,99,235,.40) !important; }

      .btn-success {
        background: linear-gradient(135deg,#059669,#047857) !important;
        border: none !important; border-radius: 10px !important;
        font-weight: 700 !important; font-size: 13px !important;
        padding: 10px 22px !important; color: #fff !important;
        box-shadow: 0 3px 10px rgba(5,150,105,.30) !important;
        transition: transform .15s !important;
      }
      .btn-success:hover { transform: translateY(-1px) !important; }

      /* ── RULE EDITOR ── */
      .rule-row {
        background: #f8fafc;
        border: 1.5px solid #e2e8f0;
        border-radius: 10px;
        padding: 12px 14px;
        margin-bottom: 10px;
        display: flex; align-items: center; gap: 10px;
        font-size: 12px; font-family: 'JetBrains Mono', monospace;
        transition: border-color .2s;
      }
      .rule-row:hover { border-color: #2563eb; }
      .rule-badge {
        background: #dbeafe; color: #1e40af;
        border-radius: 6px; padding: 3px 8px;
        font-weight: 600; font-size: 11px; white-space: nowrap;
      }
      .arrow-label { color: #94a3b8; font-size: 14px; }
      .score-badge {
        background: #dcfce7; color: #166534;
        border-radius: 6px; padding: 3px 8px;
        font-weight: 700; font-size: 12px; margin-left: auto;
      }
      .rule-score-input { width: 60px !important; text-align: center; display: inline-block; }

      /* ── STATUS / ALERT ── */
      .status-bar {
        padding: 10px 16px; border-radius: 10px;
        font-size: 12px; font-weight: 600;
        margin-top: 12px; display: none;
      }
      .status-success { background: #d1fae5; color: #065f46; border: 1px solid #a7f3d0; display: block; }
      .status-error   { background: #fee2e2; color: #991b1b; border: 1px solid #fca5a5; display: block; }
      .status-info    { background: #dbeafe; color: #1e40af; border: 1px solid #93c5fd; display: block; }

      /* ── DATA TABLE ── */
      .dataTables_wrapper { font-size: 12px; }
      table.dataTable thead th {
        background: #f1f5f9; color: #374151;
        font-weight: 700; font-size: 11px;
        text-transform: uppercase; letter-spacing: .5px;
      }

      /* ── TEMPLATE BOX ── */
      .template-box {
        background: #f8fafc; border: 1.5px dashed #94a3b8;
        border-radius: 10px; padding: 14px 16px;
        font-family: 'JetBrains Mono', monospace; font-size: 11px;
        color: #475569; line-height: 1.7; white-space: pre-wrap;
      }

      .divider { height: 1px; background: #e2e8f0; margin: 20px 0; }

      /* ── PROGRESS ── */
      .progress { border-radius: 99px; height: 8px; }
      .progress-bar { border-radius: 99px; background: linear-gradient(90deg,#2563eb,#06b6d4); }

      /* scroll */
      ::-webkit-scrollbar { width: 6px; }
      ::-webkit-scrollbar-track { background: #f1f5f9; }
      ::-webkit-scrollbar-thumb { background: #cbd5e1; border-radius: 3px; }
    "))
  ),
  
  # ── HEADER ──
  div(class = "app-header",
      div(class = "app-title", "Converter of Assessment Scores with Tiered Instruments"),
      div(class = "app-subtitle", "Konverter skor 0/1 per jawaban & alasan sesuai pedoman penskoran Anda")
  ),
  
  div(style = "max-width:1100px; margin:0 auto; padding:0 20px 40px;",
      
      fluidRow(
        
        # ── LEFT PANEL ──
        column(5,
               
               # STEP 1: TIER
               div(class = "card",
                   div(class = "card-title-row",
                       span(class = "step-badge", "1"),
                       div(class = "card-title", "Pilih Jumlah Tier")
                   ),
                   selectInput("n_tier", NULL,
                               choices = c("2 Tier" = 2, "3 Tier" = 3, "4 Tier" = 4),
                               selected = 2, width = "100%"
                   ),
                   div(style = "font-size:12px; color:#64748b; margin-top:4px;",
                       "Jumlah tier = jumlah komponen per butir (jawaban, alasan, dst.)"
                   )
               ),
               
               # STEP 2: RULES
               div(class = "card",
                   div(class = "card-title-row",
                       span(class = "step-badge", "2"),
                       div(class = "card-title", "Aturan Penskoran")
                   ),
                   
                   div(style = "font-size:12px; color:#64748b; margin-bottom:14px;",
                       "Masukkan petunjuk penskoran. Format satu baris per aturan:",
                       br(),
                       tags$code("pola_biner = skor", style="background:#f1f5f9;padding:2px 6px;border-radius:4px;"),
                       br(), br(),
                       "Contoh 2-tier:",
                   ),
                   div(class = "template-box", id = "template_box",
                       HTML("11 = 4<br>10 = 3<br>01 = 2<br>00 = 1")
                   ),
                   br(),
                   textAreaInput("rules_text", "Aturan Penskoran Anda:",
                                 value = paste("11 = 4", "10 = 3", "01 = 2", "00 = 1", sep = "\n"),
                                 rows = 6, width = "100%",
                                 placeholder = "11 = 4\n10 = 3\n01 = 2\n00 = 1"
                   ),
                   actionButton("parse_rules", "✔ Terapkan Aturan", class = "btn btn-primary", width = "100%"),
                   div(id = "rules_status", class = "status-bar")
               ),
               
               # STEP 3: UPLOAD
               div(class = "card",
                   div(class = "card-title-row",
                       span(class = "step-badge", "3"),
                       div(class = "card-title", "Upload File Excel")
                   ),
                   div(style = "font-size:12px; color:#64748b; margin-bottom:12px;",
                       "Format kolom Excel:",
                       br(),
                       tags$code("Jwb_1 | Als_1 | Jwb_2 | Als_2 | ...",
                                 style="background:#f1f5f9;padding:3px 8px;border-radius:4px;font-size:11px;"),
                       br(), br(),
                       "Nilai tiap sel harus 0 atau 1."
                   ),
                   fileInput("file_input", NULL, accept = c(".xlsx",".xls"),
                             buttonLabel = "📂 Pilih File", placeholder = "Belum ada file dipilih"),
                   div(id = "upload_status", class = "status-bar")
               ),
               
               # STEP 4: PROCESS
               div(class = "card",
                   div(class = "card-title-row",
                       span(class = "step-badge", "4"),
                       div(class = "card-title", "Proses & Unduh")
                   ),
                   actionButton("process_btn", "⚙ Proses Konversi", class = "btn btn-primary", width = "100%"),
                   br(), br(),
                   downloadButton("download_btn", "⬇ Unduh Hasil (.xlsx)", class = "btn btn-success", width = "100%"),
                   div(id = "process_status", class = "status-bar")
               )
        ),
        
        # ── RIGHT PANEL ──
        column(7,
               
               # Rule Preview
               div(class = "card",
                   div(class = "card-title-row",
                       span(class = "step-badge", "◎"),
                       div(class = "card-title", "Preview Aturan Aktif")
                   ),
                   uiOutput("rules_preview")
               ),
               
               # Preview Table
               div(class = "card",
                   div(class = "card-title-row",
                       span(class = "step-badge", "◎"),
                       div(class = "card-title", "Preview Hasil Skor")
                   ),
                   uiOutput("preview_table_ui")
               )
        )
      )
  )
)

# ─── SERVER ──────────────────────────────────────────────────────────────────
server <- function(input, output, session) {
  
  rv <- reactiveValues(
    rules     = NULL,  # named vector: names = "11","10",... values = scores
    raw_data  = NULL,  # original uploaded df
    scored    = NULL,  # result df with skor columns
    n_items   = 0,
    n_tier_val= 2
  )
  
  # ── Update template when tier changes ──
  observeEvent(input$n_tier, {
    nt <- as.integer(input$n_tier)
    rv$n_tier_val <- nt
    combos <- expand.grid(rep(list(c(1,0)), nt))
    combos <- combos[do.call(order, lapply(combos, function(x) -x)), , drop = FALSE]
    n_combos <- nrow(combos)
    lines <- vapply(seq_len(n_combos), function(i) {
      pat <- paste(combos[i,], collapse="")
      sc  <- n_combos - i + 1
      sprintf("%s = %d", pat, sc)
    }, character(1))
    tmpl <- paste(lines, collapse = "\n")
    updateTextAreaInput(session, "rules_text", value = tmpl)
    # also update template display
    shinyjs::html("template_box", gsub("\n","<br/>", tmpl))
    rv$rules <- NULL
    rv$scored <- NULL
  })
  
  # ── Parse Rules ──
  observeEvent(input$parse_rules, {
    txt <- trimws(input$rules_text)
    if (nchar(txt) == 0) {
      shinyjs::addClass("rules_status", "status-error")
      shinyjs::html("rules_status", "⚠ Aturan tidak boleh kosong.")
      return()
    }
    
    lines <- strsplit(txt, "\n")[[1]]
    lines <- lines[nchar(trimws(lines)) > 0]
    
    rules <- tryCatch({
      parsed <- lapply(lines, function(l) {
        parts <- strsplit(l, "=")[[1]]
        if (length(parts) != 2) stop("Format salah: ", l)
        pat <- trimws(gsub("[^01]","", parts[1]))
        sc  <- as.numeric(trimws(parts[2]))
        if (is.na(sc)) stop("Skor bukan angka: ", l)
        list(pattern = pat, score = sc)
      })
      setNames(
        sapply(parsed, `[[`, "score"),
        sapply(parsed, `[[`, "pattern")
      )
    }, error = function(e) {
      shinyjs::removeClass("rules_status", "status-success")
      shinyjs::addClass("rules_status", "status-error")
      shinyjs::html("rules_status", paste("⚠ Error:", conditionMessage(e)))
      NULL
    })
    
    if (!is.null(rules)) {
      rv$rules <- rules
      shinyjs::removeClass("rules_status", "status-error")
      shinyjs::addClass("rules_status", "status-success")
      shinyjs::html("rules_status",
                    sprintf("✔ %d aturan berhasil dimuat.", length(rules)))
    }
  })
  
  # ── Rules Preview ──
  output$rules_preview <- renderUI({
    if (is.null(rv$rules)) {
      return(div(style="color:#94a3b8;font-size:13px;","Belum ada aturan aktif. Klik Terapkan Aturan terlebih dahulu."))
    }
    nt <- rv$n_tier_val
    tier_labels <- c("Jawaban","Alasan","Tier-3","Tier-4")[seq_len(nt)]
    
    rows <- lapply(seq_along(rv$rules), function(i) {
      pat <- names(rv$rules)[i]
      sc  <- rv$rules[[i]]
      bits <- strsplit(pat, "")[[1]]
      badges <- lapply(seq_along(bits), function(j) {
        v <- bits[j]
        bg <- if (v=="1") "#d1fae5" else "#fee2e2"
        col<- if (v=="1") "#065f46"  else "#991b1b"
        span(style=sprintf("background:%s;color:%s;border-radius:6px;padding:3px 8px;font-weight:700;font-size:11px;margin-right:4px;font-family:'JetBrains Mono',monospace;", bg, col),
             sprintf("%s:%s", tier_labels[j], v)
        )
      })
      div(class="rule-row",
          do.call(tagList, badges),
          span(class="arrow-label","="),
          span(class="score-badge", paste("Skor", sc))
      )
    })
    do.call(tagList, rows)
  })
  
  # ── Upload ──
  observeEvent(input$file_input, {
    req(input$file_input)
    tryCatch({
      df <- read_excel(input$file_input$datapath)
      rv$raw_data <- df
      shinyjs::removeClass("upload_status","status-error")
      shinyjs::addClass("upload_status","status-success")
      shinyjs::html("upload_status",
                    sprintf("✔ File dimuat: %d baris × %d kolom", nrow(df), ncol(df)))
      rv$scored <- NULL
    }, error = function(e) {
      shinyjs::removeClass("upload_status","status-success")
      shinyjs::addClass("upload_status","status-error")
      shinyjs::html("upload_status", paste("⚠", conditionMessage(e)))
    })
  })
  
  # ── Process ──
  observeEvent(input$process_btn, {
    req(rv$rules, rv$raw_data)
    
    nt  <- rv$n_tier_val
    df  <- rv$raw_data
    nc  <- ncol(df)
    
    if (nc %% nt != 0) {
      shinyjs::addClass("process_status","status-error")
      shinyjs::html("process_status",
                    sprintf("⚠ Jumlah kolom (%d) tidak habis dibagi %d tier.", nc, nt))
      return()
    }
    
    n_items <- nc / nt
    rv$n_items <- n_items
    
    result <- tryCatch({
      out <- data.frame(matrix(NA, nrow=nrow(df), ncol=n_items))
      names(out) <- paste0("Skor_Butir_", seq_len(n_items))
      
      for (item in seq_len(n_items)) {
        col_start <- (item-1)*nt + 1
        col_end   <- item*nt
        chunk     <- df[, col_start:col_end, drop=FALSE]
        
        pats <- apply(chunk, 1, function(r) paste(as.integer(r), collapse=""))
        scores <- vapply(pats, function(p) {
          if (p %in% names(rv$rules)) rv$rules[[p]] else NA_real_
        }, numeric(1))
        out[, item] <- scores
      }
      out
    }, error = function(e) {
      shinyjs::addClass("process_status","status-error")
      shinyjs::html("process_status", paste("⚠ Error:", conditionMessage(e)))
      NULL
    })
    
    if (!is.null(result)) {
      rv$scored <- result
      n_na <- sum(is.na(result))
      shinyjs::removeClass("process_status","status-error")
      shinyjs::addClass("process_status","status-success")
      msg <- sprintf("✔ Konversi selesai: %d butir × %d responden.", n_items, nrow(df))
      if (n_na > 0) msg <- paste(msg, sprintf("(%d sel tidak cocok aturan = NA)", n_na))
      shinyjs::html("process_status", msg)
    }
  })
  
  # ── Preview Table ──
  output$preview_table_ui <- renderUI({
    if (is.null(rv$scored)) {
      return(div(style="color:#94a3b8;font-size:13px;","Hasil akan tampil setelah konversi."))
    }
    DTOutput("score_table")
  })
  
  output$score_table <- renderDT({
    req(rv$scored)
    datatable(rv$scored,
              options = list(
                pageLength = 10, scrollX = TRUE,
                dom = "tip", language = list(paginate = list(previous="‹", `next`="›"))
              ),
              rownames = TRUE, class = "compact hover stripe"
    )
  })
  
  # ── Download ──
  output$download_btn <- downloadHandler(
    filename = function() paste0("hasil_skor_tier", rv$n_tier_val, "_", format(Sys.time(),"%Y%m%d_%H%M%S"), ".xlsx"),
    content  = function(file) {
      req(rv$scored)
      wb <- createWorkbook()
      addWorksheet(wb, "Skor Butir")
      
      # Header style
      hs <- createStyle(fgFill="#1e3a5f", fontColour="white", fontName="Calibri",
                        fontSize=11, textDecoration="bold", halign="CENTER",
                        border="Bottom", borderColour="#2563eb", borderStyle="medium")
      # Data style
      ds <- createStyle(fontName="Calibri", fontSize=10, halign="CENTER",
                        border="LeftRight", borderColour="#e2e8f0", borderStyle="thin")
      # Alt row
      as2 <- createStyle(fgFill="#f0f9ff", fontName="Calibri", fontSize=10,
                         halign="CENTER")
      
      writeData(wb, "Skor Butir", rv$scored, startRow=1, startCol=1, headerStyle=hs)
      addStyle(wb,"Skor Butir", ds, rows=2:(nrow(rv$scored)+1),
               cols=1:ncol(rv$scored), gridExpand=TRUE)
      # Alt rows
      even_rows <- seq(3, nrow(rv$scored)+1, by=2)
      if (length(even_rows)>0)
        addStyle(wb,"Skor Butir", as2, rows=even_rows,
                 cols=1:ncol(rv$scored), gridExpand=TRUE)
      
      setColWidths(wb,"Skor Butir", cols=1:ncol(rv$scored), widths=14)
      freezePane(wb,"Skor Butir", firstRow=TRUE)
      
      # Metadata sheet
      addWorksheet(wb,"Info Penskoran")
      meta <- data.frame(
        Pola  = names(rv$rules),
        Skor  = rv$rules,
        row.names = NULL
      )
      hs2 <- createStyle(fgFill="#2563eb", fontColour="white", fontName="Calibri",
                         fontSize=11, textDecoration="bold", halign="CENTER")
      writeData(wb,"Info Penskoran", meta, headerStyle=hs2)
      setColWidths(wb,"Info Penskoran", cols=1:2, widths=20)
      
      saveWorkbook(wb, file, overwrite=TRUE)
    }
  )
}

shinyApp(ui, server)