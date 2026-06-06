# =============================================================================
# Module: Interactive Data Exploration (teal wrapper)
# =============================================================================

mod_teal_ui <- function(id) {
  ns <- NS(id)
  tagList(
    fluidRow(
      box(
        title = "Data Exploration", width = 12, status = "primary",
        solidHeader = TRUE,
        tags$div(
          style = "text-align:center; padding:40px; background:#f8f9fa; border:2px dashed #dee2e6; border-radius:8px;",
          tags$i(class = "fas fa-search fa-3x text-muted"),
          tags$h4("Interactive Exploration with teal"),
          tags$p(class = "text-muted", "Click below to launch the teal app in a new window."),
          tags$br(),
          actionButton(ns("launch_teal"), "Launch teal Explorer",
                       class = "btn-lg btn-primary",
                       icon = icon("external-link-alt"))
        )
      )
    ),
    fluidRow(
      box(
        title = "Quick Summary", width = 6, status = "info",
        solidHeader = TRUE,
        uiOutput(ns("quick_summary"))
      ),
      box(
        title = "Variable Explorer", width = 6, status = "info",
        solidHeader = TRUE,
        selectInput(ns("dataset_select"), "Select Dataset",
                    choices = c("ADSL", "ADAE", "ADCM", "ADLB", "ADTTE")),
        DT::dataTableOutput(ns("var_table"))
      )
    )
  )
}

mod_teal_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns

    # Launch teal
    observeEvent(input$launch_teal, {
      # In production: launch teal app in a new R session or embedded iframe
      showNotification(
        "Teal explorer would launch in a new session with: teal::init(ADSL, ADAE, ...) 
         with CDISC modules for ADaM exploration.",
        type = "info", duration = 8
      )

      # Production code (commented):
      # library(teal)
      # library(teal.modules.cdisc)
      # app <- init(
      #   data = teal_data(ADSL = adsl_data, ADAE = adae_data),
      #   modules = root_module(
      #     tm_data_table("Data Table"),
      #     tm_t_summary("Summary", label = "Summary"),
      #     tm_g_scatterplot("Scatterplot", x = "AGE", y = "AVAL"),
      #     tm_t_events("Events", label = "AE Summary")
      #   )
      # )
      # shinyApp(app$ui, app$server)
    })

    # Quick summary
    output$quick_summary <- renderUI({
      tags$div(
        tags$h5("ADSL Summary"),
        tags$table(class = "table table-sm",
          tags$tr(tags$td("Total subjects"),  tags$td(tags$strong("320"))),
          tags$tr(tags$td("Xanomeline"),      tags$td("148 (46.3%)")),
          tags$tr(tags$td("Placebo"),          tags$td("172 (53.8%)")),
          tags$tr(tags$td("Age, mean"),        tags$td("65.0 years")),
          tags$tr(tags$td("Female"),           tags$td("160 (50.0%)")),
          tags$tr(tags$td("Completed study"),  tags$td("245 (76.6%)")),
          tags$tr(tags$td("Discontinued"),     tags$td("75 (23.4%)"))
        )
      )
    })

    # Variable explorer
    output$var_table <- DT::renderDataTable({
      vars <- switch(input$dataset_select,
        "ADSL" = data.frame(
          Variable = c("USUBJID", "TRT01P", "AGE", "SEX", "RACE", "DTHDT", "EOSDT"),
          Label    = c("Subject ID", "Planned Treatment", "Age", "Sex", "Race", "Death Date", "End of Study Date"),
          Type     = c("character", "character", "numeric", "character", "character", "character", "character"),
          NonMiss  = c(320, 320, 320, 320, 320, 12, 320),
          check.names = FALSE
        ),
        "ADAE" = data.frame(
          Variable = c("USUBJID", "AEDECOD", "AESTDTC", "AESEV", "AEREL", "AESER"),
          Label    = c("Subject ID", "Preferred Term", "Start Date", "Severity", "Causality", "Serious"),
          Type     = c("character", "character", "character", "character", "character", "character"),
          NonMiss  = c(1247, 1247, 1244, 1247, 1247, 1247),
          check.names = FALSE
        ),
        data.frame(Variable = "(loading...)", Label = "", Type = "", NonMiss = 0, check.names = FALSE)
      )
      DT::datatable(vars, options = list(searching = FALSE, pageLength = 10), rownames = FALSE)
    })
  })
}
