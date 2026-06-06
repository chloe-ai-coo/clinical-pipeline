# =============================================================================
# Module: Data Cut Configuration
# =============================================================================

mod_datacut_ui <- function(id) {
  ns <- NS(id)
  tagList(
    fluidRow(
      # Config panel
      box(
        title = "Cut Configuration", width = 5, status = "primary",
        solidHeader = TRUE,
        # Date picker
        tags$label("Cut-off Date"),
        dateInput(
          ns("cutoff_date"),
          label = NULL,
          value = Sys.Date(),
          max = Sys.Date()
        ),
        tags$hr(),
        # Population rules
        tags$label("Population Rules"),
        tags$div(id = ns("pop_rules_container")),
        actionButton(ns("add_pop"), "Add Population", class = "btn-sm btn-outline-primary"),
        tags$hr(),
        actionButton(ns("run_cut"), "Run Data Cut", class = "btn-primary btn-block"),
        tags$br(),
        actionButton(ns("compare_cut"), "Compare with Previous Cut", class = "btn-outline-secondary btn-block btn-sm")
      ),
      # Preview panel
      box(
        title = "Population Preview", width = 7, status = "info",
        solidHeader = TRUE,
        DT::dataTableOutput(ns("pop_preview")),
        tags$hr(),
        tags$strong("Excluded Subjects:"),
        DT::dataTableOutput(ns("excluded_table"))
      )
    )
  )
}

mod_datacut_server <- function(id) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns

    # Reactive: population rules
    pop_rules <- reactiveVal(list(
      list(name = "ITT",     rule = "~TRUE"),
      list(name = "mITT",    rule = '~TRT01P != "" & !is.na(AVAL01)'),
      list(name = "Safety",  rule = '~TRT01A != ""'),
      list(name = "PP",      rule = '~PPROTFL == "Y"')
    ))

    # Render current rules
    observe({
      rules <- pop_rules()
      output_list <- lapply(seq_along(rules), function(i) {
        fluidRow(
          col(
            width = 4,
            textInput(ns(paste0("pop_name_", i)), NULL, value = rules[[i]]$name)
          ),
          col(
            width = 7,
            textInput(ns(paste0("pop_rule_", i)), NULL, value = rules[[i]]$rule)
          ),
          col(
            width = 1,
            actionButton(ns(paste0("pop_del_", i)), NULL, icon = icon("trash"),
                         class = "btn-sm btn-danger")
          )
        )
      })
      insertUI(
        selector = paste0("#", ns("pop_rules_container")),
        ui = do.call(tagList, output_list),
        where = "beforeEnd"
      )
    })

    # Add new population
    observeEvent(input$add_pop, {
      current <- pop_rules()
      current <- c(current, list(list(name = "New", rule = "~TRUE")))
      pop_rules(current)
    })

    # Preview table
    output$pop_preview <- DT::renderDataTable({
      # In production: run datacutr::population_cut() and count
      preview <- data.frame(
        Population = c("ITT", "mITT", "Safety", "PP"),
        Subjects   = c(320, 280, 295, 245),
        `AE Records` = c(1247, 1102, 1189, 987),
        Excluded   = c(0, 40, 25, 75),
        check.names = FALSE
      )
      DT::datatable(preview, options = list(searching = FALSE, lengthChange = FALSE), rownames = FALSE)
    })

    # Excluded table
    output$excluded_table <- DT::renderDataTable({
      excluded <- data.frame(
        USUBJID = c("XYZ-0012", "XYZ-0045", "XYZ-0089"),
        Population = c("mITT", "PP", "PP"),
        Reason = c("No baseline value", "Protocol violation", "Early withdrawal"),
        check.names = FALSE
      )
      DT::datatable(excluded, options = list(searching = FALSE, pageLength = 5), rownames = FALSE)
    })

    # Run cut
    observeEvent(input$run_cut, {
      showNotification("Running data cut...", type = "message", duration = 3)
      # In production: callr::r_bg() to run targets pipeline M1
      # For now, show a simulated result
      showNotification("Data cut completed. 4 populations extracted.", type = "message")
    })

    # Compare cuts
    observeEvent(input$compare_cut, {
      showNotification("Compare feature coming soon.", type = "warning")
    })
  })
}
