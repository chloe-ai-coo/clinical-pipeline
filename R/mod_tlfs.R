# =============================================================================
# Module: TLF Generation & Preview
# =============================================================================

mod_tlfs_ui <- function(id) {
  ns <- NS(id)
  tagList(
    fluidRow(
      box(
        title = "TLF List", width = 5, status = "primary",
        solidHeader = TRUE,
        DT::dataTableOutput(ns("tlf_list"))
      ),
      box(
        title = "Preview", width = 7, status = "info",
        solidHeader = TRUE,
        htmlOutput(ns("tlf_preview")),
        tags$hr(),
        downloadButton(ns("export_rtf"), "Export RTF", class = "btn-sm"),
        downloadButton(ns("export_html"), "Export HTML", class = "btn-sm btn-outline-primary"),
        downloadButton(ns("export_pdf"), "Export PDF", class = "btn-sm btn-outline-secondary")
      )
    )
  )
}

mod_tlfs_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns

    # TLF list
    output$tlf_list <- DT::renderDataTable({
      tlfs <- data.frame(
        ID    = paste0("TLG", sprintf("%02d", 1:10)),
        Title = c(
          "Demographics",
          "Disposition",
          "Exposure",
          "AE Summary",
          "AE by SOC/PT",
          "Lab Shifts",
          "KM: OS",
          "KM: PFS",
          "Forest: Subgroup",
          "Exposure-Response"
        ),
        Type  = c(rep("Table", 6), "Figure", "Figure", "Figure", "Figure"),
        Status = c("Complete", "Complete", "Complete", "Complete", "Complete",
                   "Complete", "Complete", "Complete", "Running", "Pending"),
        check.names = FALSE
      )
      DT::datatable(
        tlfs,
        options = list(searching = FALSE, pageLength = 10, lengthChange = FALSE),
        rownames = FALSE,
        selection = "single"
      )
    })

    # Preview (placeholder)
    output$tlf_preview <- renderUI({
      HTML('
        <div style="padding:20px; background:#f8f9fa; border:1px solid #dee2e6; border-radius:4px;">
          <h5>Table 14.1.1 — Demographics and Baseline Characteristics</h5>
          <table class="table table-sm table-bordered">
            <thead class="thead-light">
              <tr>
                <th></th>
                <th>Xanomeline (N=148)</th>
                <th>Placebo (N=172)</th>
                <th>Total (N=320)</th>
              </tr>
            </thead>
            <tbody>
              <tr><td><strong>Age, mean (SD)</strong></td><td>65.2 (8.4)</td><td>64.8 (7.9)</td><td>65.0 (8.1)</td></tr>
              <tr><td><strong>Sex, n (%)</strong></td><td></td><td></td><td></td></tr>
              <tr><td>&nbsp;&nbsp;Female</td><td>72 (48.6%)</td><td>88 (51.2%)</td><td>160 (50.0%)</td></tr>
              <tr><td>&nbsp;&nbsp;Male</td><td>76 (51.4%)</td><td>84 (48.8%)</td><td>160 (50.0%)</td></tr>
              <tr><td><strong>Race, n (%)</strong></td><td></td><td></td><td></td></tr>
              <tr><td>&nbsp;&nbsp;White</td><td>120 (81.1%)</td><td>140 (81.4%)</td><td>260 (81.3%)</td></tr>
              <tr><td>&nbsp;&nbsp;Other</td><td>28 (18.9%)</td><td>32 (18.6%)</td><td>60 (18.8%)</td></tr>
            </tbody>
          </table>
        </div>
      ')
    })

    # Export buttons (placeholders)
    output$export_rtf <- downloadHandler(
      filename = function() "TLG01_demographics.rtf",
      content = function(file) {
        # In production: chevron + tfrmt → RTF
        writeLines("RTF export placeholder", file)
        showNotification("RTF exported.", type = "message")
      }
    )

    output$export_html <- downloadHandler(
      filename = function() "TLG01_demographics.html",
      content = function(file) {
        writeLines("<html><body><h1>Placeholder</h1></body></html>", file)
      }
    )

    output$export_pdf <- downloadHandler(
      filename = function() "TLG01_demographics.pdf",
      content = function(file) {
        showNotification("PDF export coming soon.", type = "warning")
      }
    )
  })
}
