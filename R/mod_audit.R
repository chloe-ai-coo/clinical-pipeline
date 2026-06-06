# =============================================================================
# Module: Audit Trail
# =============================================================================

mod_audit_ui <- function(id) {
  ns <- NS(id)
  tagList(
    fluidRow(
      box(
        title = "Audit Trail", width = 12, status = "dark",
        solidHeader = TRUE,
        # Filters
        fluidRow(
          col(width = 3, selectInput(ns("event_filter"), "Event Type",
                                     choices = c("All", "DATA_CUT", "ADERIVE", "QC_CHECK", "INGEST", "EXPORT"),
                                     selected = "All")),
          col(width = 3, dateRangeInput(ns("date_range"), "Date Range",
                                        start = Sys.Date() - 7, end = Sys.Date())),
          col(width = 3, textInput(ns("search_text"), "Search", placeholder = "Search audit log...")),
          col(width = 3, tags$div(style = "margin-top:25px;",
            actionButton(ns("refresh_log"), "Refresh", class = "btn-sm btn-outline-primary"),
            downloadButton(ns("export_log"), "Export", class = "btn-sm")
          ))
        ),
        tags$hr(),
        # Audit log
        DT::dataTableOutput(ns("audit_table"))
      )
    ),
    fluidRow(
      box(
        title = "Data Lineage", width = 6, status = "info",
        solidHeader = TRUE, collapsible = TRUE,
        uiOutput(ns("lineage_graph"))
      ),
      box(
        title = "Compare Runs", width = 6, status = "warning",
        solidHeader = TRUE, collapsible = TRUE,
        fluidRow(
          col(width = 6, selectInput(ns("run_a"), "Run A", choices = c("Current", "Run #12", "Run #11", "Run #10"))),
          col(width = 6, selectInput(ns("run_b"), "Run B", choices = c("Run #11", "Run #12", "Run #10")))
        ),
        actionButton(ns("compare_runs"), "Compare", class = "btn-sm btn-warning"),
        DT::dataTableOutput(ns("compare_result"))
      )
    )
  )
}

mod_audit_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns

    # Audit table
    output$audit_table <- DT::renderDataTable({
      log <- data.frame(
        Timestamp = c(
          "2025-06-30 12:05:03",
          "2025-06-30 11:58:12",
          "2025-06-30 11:30:05",
          "2025-06-30 10:45:00",
          "2025-06-30 10:30:00",
          "2025-06-29 16:22:11",
          "2025-06-29 14:15:33"
        ),
        Event = c("DATA_CUT", "ADERIVE", "QC_CHECK", "INGEST", "ADERIVE", "DATA_CUT", "QC_CHECK"),
        Detail = c(
          "Cut-off: 2025-06-30. mITT: 280 subjects. 40 excluded.",
          "ADSL derived. 320 rows x 45 vars. hash: a3f8c2",
          "ADAE warnings: 3 missing AESTDTC",
          "Loaded 5 SDTM domains. dm:320 ae:1247 cm:2103 lb:12847 ae_rel:456",
          "ADAE derived. 1247 rows x 38 vars. hash: b7e1d4",
          "Cut-off: 2025-03-31. mITT: 245 subjects. 75 excluded.",
          "ADAE warnings: 1 missing AESTDTC"
        ),
        User    = rep("statistician@pharmaron.com", 7),
        Version = c("v2.1", "v2.1", "v2.1", "v2.1", "v2.1", "v2.0", "v2.0"),
        check.names = FALSE
      )

      # Apply filters
      if (input$event_filter != "All") {
        log <- log[log$Event == input$event_filter, ]
      }

      DT::datatable(
        log,
        options = list(
          pageLength = 15,
          order = list(list(0, "desc")),
          searching = TRUE
        ),
        rownames = FALSE
      )
    })

    # Lineage
    output$lineage_graph <- renderUI({
      HTML('
        <div class="lineage-graph" style="font-family:monospace; font-size:13px; line-height:1.8;">
          <div>📄 <strong>dm.xpt</strong> ──────────┐</div>
          <div>📄 <strong>ae.xpt</strong> ──────────┼──▶ ✂️ <strong>datacutr</strong> ──▶ 🔧 <strong>admiral</strong> ──▶ 📋 <strong>chevron</strong> ──▶ 📦 <strong>xportr</strong></div>
          <div>📄 <strong>cm.xpt</strong> ──────────┤         │                    │</div>
          <div>📄 <strong>lb.xpt</strong> ──────────┤         ▼                    ▼</div>
          <div>📄 <strong>ae_rel.xpt</strong> ─────┘     ✅ mITT              TLG01-TLG10</div>
          <div>                                 ✅ Safety</div>
          <div>                                 ✅ PP</div>
          <div>                                 ❌ 40 excluded</div>
        </div>
      ')
    })

    # Compare runs
    output$compare_result <- DT::renderDataTable({
      # Placeholder: compare two runs
      compare <- data.frame(
        Metric   = c("Subjects (ITT)", "Subjects (mITT)", "ADAE rows", "QC warnings"),
        `Run A`  = c(320, 280, 1247, 3),
        `Run B`  = c(320, 245, 987, 1),
        Delta    = c(0, -35, -260, -2),
        check.names = FALSE
      )
      DT::datatable(compare, options = list(searching = FALSE, lengthChange = FALSE), rownames = FALSE)
    })

    observeEvent(input$compare_runs, {
      showNotification("Comparing runs...", type = "message")
    })

    output$export_log <- downloadHandler(
      filename = function() paste0("audit_log_", Sys.Date(), ".csv"),
      content = function(file) write.csv(data.frame(
        Timestamp = Sys.time(), Event = "EXPORT", Detail = "Audit log exported"
      ), file, row.names = FALSE)
    )
  })
}
