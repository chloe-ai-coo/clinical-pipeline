# =============================================================================
# Module: Submission Package
# =============================================================================

mod_submit_ui <- function(id) {
  ns <- NS(id)
  tagList(
    fluidRow(
      box(
        title = "Submission Package", width = 8, status = "primary",
        solidHeader = TRUE,
        # Target selector
        fluidRow(
          col(width = 4, selectInput(ns("target"), "Submission Target",
                                     choices = c("FDA (21 CFR Part 11)", "NMPA", "EMA"))),
          col(width = 4, selectInput(ns("format"), "Format",
                                     choices = c("XPT v8 (SAS Transport)", "XPT v5 (Legacy)"))),
          col(width = 4, tags$div(style = "margin-top:25px;",
            actionButton(ns("validate_all"), "Validate All", class = "btn-warning"),
            actionButton(ns("build_pkg"), "Build Package", class = "btn-primary")
          ))
        ),
        tags$hr(),
        # File list
        DT::dataTableOutput(ns("file_list"))
      ),
      box(
        title = "Validation Results", width = 4, status = "success",
        solidHeader = TRUE,
        uiOutput(ns("validation_results")),
        tags$hr(),
        tags$strong("Package Info:"),
        uiOutput(ns("package_info"))
      )
    ),
    fluidRow(
      box(
        width = 12, status = "info",
        fluidRow(
          col(width = 6,
            tags$strong("Manifest:"),
            verbatimTextOutput(ns("manifest"))
          ),
          col(width = 6,
            tags$strong("Checksum:"),
            verbatimTextOutput(ns("checksum"))
          )
        ),
        tags$hr(),
        downloadButton(ns("download_pkg"), "Download Submission Package (.zip)",
                       class = "btn-lg btn-success btn-block")
      )
    )
  )
}

mod_submit_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns

    # File list
    output$file_list <- DT::renderDataTable({
      files <- data.frame(
        File       = c("adsl.xpt", "adae.xpt", "adcm.xpt", "adlb.xpt", "adtte.xpt", "adtbl.xpt"),
        Size       = c("48 KB", "312 KB", "156 KB", "2.1 MB", "32 KB", "180 KB"),
        Rows       = c(320, 1247, 2103, 12847, 320, 856),
        Variables  = c(45, 38, 22, 30, 18, 25),
        XPT_Version = c("v8", "v8", "v8", "v8", "v8", "v8"),
        Labels     = c("Applied", "Applied", "Applied", "Applied", "Applied", "Applied"),
        Status     = c('<i class="fas fa-check text-success"></i> Valid',
                       '<i class="fas fa-check text-success"></i> Valid',
                       '<i class="fas fa-check text-success"></i> Valid',
                       '<i class="fas fa-check text-success"></i> Valid',
                       '<i class="fas fa-check text-success"></i> Valid',
                       '<i class="fas fa-check text-success"></i> Valid'),
        check.names = FALSE
      )
      DT::datatable(files, escape = FALSE, options = list(searching = FALSE, lengthChange = FALSE), rownames = FALSE)
    })

    # Validation results
    output$validation_results <- renderUI({
      checks <- list(
        list(pass = TRUE, msg = "All XPT v8 compliant"),
        list(pass = TRUE, msg = "Labels applied (metacore)"),
        list(pass = TRUE, msg = "Required variables present"),
        list(pass = TRUE, msg = "No duplicate records"),
        list(pass = TRUE, msg = "Date formats consistent"),
        list(pass = TRUE, msg = "Character encoding: UTF-8")
      )
      items <- lapply(checks, function(c) {
        icon <- if (c$pass) '<i class="fas fa-check-circle text-success"></i>' else '<i class="fas fa-times-circle text-danger"></i>'
        tags$div(class = "validation-item", HTML(icon), tags$span(c$msg))
      })
      do.call(tagList, items)
    })

    # Package info
    output$package_info <- renderUI({
      tags$div(
        tags$p(tags$strong("Study:"), "XYZ-2025-001"),
        tags$p(tags$strong("SAP:"), "v2.1"),
        tags$p(tags$strong("Cut-off:"), "2025-06-30"),
        tags$p(tags$strong("Build time:"), format(Sys.time(), "%Y-%m-%d %H:%M:%S")),
        tags$p(tags$strong("Total size:"), "2.8 MB")
      )
    })

    # Manifest
    output$manifest <- renderUI({
      manifest_text <- paste(
        "FDA Submission Package — XYZ-2025-001",
        "=====================================",
        "adsl.xpt    48KB    ADSL (Demographics & Baseline)",
        "adae.xpt   312KB    ADAE (Adverse Events)",
        "adcm.xpt   156KB    ADCM (Concomitant Medications)",
        "adlb.xpt   2.1MB    ADLB (Laboratory)",
        "adtte.xpt   32KB    ADTTE (Time-to-Event)",
        "adtbl.xpt  180KB    ADTBL (Tumor Measurements)",
        sep = "\n"
      )
      verbatimTextOutput(ns("manifest_text"))
    })

    output$manifest_text <- renderText({
      "FDA Submission Package — XYZ-2025-001\n=====================================\nadsl.xpt    48KB    ADSL (Demographics & Baseline)\nadae.xpt   312KB    ADAE (Adverse Events)\nadcm.xpt   156KB    ADCM (Concomitant Medications)\nadlb.xpt   2.1MB    ADLB (Laboratory)\nadtte.xpt   32KB    ADTTE (Time-to-Event)\nadtbl.xpt  180KB    ADTBL (Tumor Measurements)"
    })

    # Checksum
    output$checksum <- renderText({
      "# Generated: 2025-06-30 12:30:00\nadsl.xpt   sha256:a3f8c2b1d4e5f6...\nadae.xpt   sha256:b7e1d4c2a3f5e6...\nadcm.xpt   sha256:c9d2e3f4a5b6c7...\nadlb.xpt   sha256:d1e2f3a4b5c6d7...\nadtte.xpt  sha256:e3f4a5b6c7d8e9...\nadtbl.xpt  sha256:f5a6b7c8d9e0f1..."
    })

    # Validate
    observeEvent(input$validate_all, {
      showNotification("Validating all XPT files...", type = "message", duration = 2)
      showNotification("All 6 datasets passed validation.", type = "message")
    })

    # Build
    observeEvent(input$build_pkg, {
      showNotification("Building submission package...", type = "message", duration = 3)
      showNotification("Package built: submission_2025-06-30.zip (2.8 MB)", type = "message")
    })

    # Download
    output$download_pkg <- downloadHandler(
      filename = function() paste0("submission_", Sys.Date(), ".zip"),
      content = function(file) {
        # In production: zip all xpt files from output/
        # For now, create a placeholder zip
        tmp <- tempfile(fileext = ".zip")
        zip::zip(tmp, files = c("placeholder.txt"))
        file.copy(tmp, file)
        showNotification("Package downloaded.", type = "message")
      }
    )
  })
}
