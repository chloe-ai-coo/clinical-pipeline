# =============================================================================
# Module: ADaM Derivation Status
# =============================================================================

mod_adam_ui <- function(id) {
  ns <- NS(id)
  tagList(
    fluidRow(
      box(
        title = "ADaM Datasets", width = 8, status = "primary",
        solidHeader = TRUE,
        DT::dataTableOutput(ns("adam_status"))
      ),
      box(
        title = "QC Issues", width = 4, status = "warning",
        solidHeader = TRUE,
        uiOutput(ns("qc_issues"))
      )
    ),
    fluidRow(
      box(
        title = "Dataset Preview", width = 12, status = "info",
        solidHeader = TRUE, collapsible = TRUE,
        DT::dataTableOutput(ns("adam_preview"))
      )
    ),
    fluidRow(
      box(
        width = 12,
        actionButton(ns("re_derive"), "Re-derive Selected", class = "btn-primary"),
        actionButton(ns("view_code"), "View Derivation Code", class = "btn-outline-secondary")
      )
    )
  )
}

mod_adam_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns

    # ADaM status table
    output$adam_status <- DT::renderDataTable({
      adam <- data.frame(
        Dataset  = c("ADSL", "ADAE", "ADCM", "ADLB", "ADTTE", "ADTBL"),
        Rows     = c(320, 1247, 2103, 12847, 320, 856),
        Vars     = c(45, 38, 22, 30, 18, 25),
        Status   = c("Complete", "Complete", "Complete", "Running", "Complete", "Pending"),
        QC       = c('<i class="fas fa-check text-success"></i>',
                     '<i class="fas fa-exclamation-triangle text-warning"></i> 3',
                     '<i class="fas fa-check text-success"></i>',
                     '<i class="fas fa-spinner fa-spin text-info"></i>',
                     '<i class="fas fa-check text-success"></i>',
                     '<i class="fas fa-clock text-muted"></i>'),
        check.names = FALSE
      )
      DT::datatable(
        adam, escape = FALSE,
        options = list(searching = FALSE, lengthChange = FALSE, pageLength = 6),
        rownames = FALSE
      )
    })

    # QC issues
    output$qc_issues <- renderUI({
      issues <- list(
        list(level = "warning", msg = "ADAE: 3 records missing AESTDTC"),
        list(level = "warning", msg = "ADAE: AENDT < AESTDTC (2 records)"),
        list(level = "info",    msg = "Suggestion: check SDTM source AE domain")
      )
      items <- lapply(issues, function(iss) {
        icon_class <- if (iss$level == "warning") "text-warning" else "text-info"
        icon_name  <- if (iss$level == "warning") "exclamation-triangle" else "info-circle"
        tags$div(
          class = "qc-item",
          tags$i(class = paste0("fas fa-", icon_name, " ", icon_class)),
          tags$span(iss$msg)
        )
      })
      do.call(tagList, items)
    })

    # Preview
    output$adam_preview <- DT::renderDataTable({
      preview <- data.frame(
        USUBJID = paste0("XYZ-", sprintf("%04d", 1:20)),
        TRT01P  = sample(c("Xanomeline", "Placebo"), 20, replace = TRUE),
        AVAL    = round(rnorm(20, 50, 15), 1),
        CHG     = round(rnorm(20, -5, 10), 1),
        stringsAsFactors = FALSE
      )
      DT::datatable(preview, options = list(pageLength = 10), rownames = FALSE)
    })

    # Actions
    observeEvent(input$re_derive, {
      showNotification("Re-deriving selected datasets...", type = "message")
    })

    observeEvent(input$view_code, {
      showNotification("Opening derivation code viewer...", type = "message")
    })
  })
}
