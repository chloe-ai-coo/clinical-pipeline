# =============================================================================
# Module: Overview Dashboard
# =============================================================================

mod_overview_ui <- function(id) {
  ns <- NS(id)
  tagList(
    # KPI cards
    fluidRow(
      valueBoxOutput(ns("vb_status"),   width = 3),
      valueBoxOutput(ns("vb_subjects"), width = 3),
      valueBoxOutput(ns("vb_records"),  width = 3),
      valueBoxOutput(ns("vb_cutoff"),   width = 3)
    ),
    fluidRow(
      # Pipeline status
      box(
        title = "Pipeline Status", width = 8, status = "primary",
        solidHeader = TRUE, collapsible = TRUE,
        htmlOutput(ns("pipeline_graph"))
      ),
      # Recent activity
      box(
        title = "Recent Activity", width = 4, status = "info",
        solidHeader = TRUE, collapsible = TRUE,
        uiOutput(ns("activity_log"))
      )
    ),
    fluidRow(
      box(
        title = "Dataset Overview", width = 12, status = "info",
        solidHeader = TRUE,
        DT::dataTableOutput(ns("dataset_table"))
      )
    )
  )
}

mod_overview_server <- function(id, pipeline_status) {
  moduleServer(id, function(input, output, session) {
    ns <- session$ns

    # KPI: Status
    output$vb_status <- renderValueBox({
      status <- pipeline_status()
      val <- if (!is.null(status)) "Running" else "Idle"
      color <- if (!is.null(status)) "warning" else "success"
      valueBox(val, "Pipeline Status", icon = icon("play-circle"), color = color)
    })

    # KPI: Subjects
    output$vb_subjects <- renderValueBox({
      n <- get_subject_count()
      valueBox(n, "Subjects", icon = icon("users"), color = "primary")
    })

    # KPI: Records
    output$vb_records <- renderValueBox({
      n <- get_record_count()
      valueBox(format(n, big.mark = ","), "Total Records", icon = icon("database"), color = "info")
    })

    # KPI: Cut-off Date
    output$vb_cutoff <- renderValueBox({
      cfg <- get_cut_config()
      valueBox(cfg$cutoff_date %||% "N/A", "Data Cut-off", icon = icon("calendar"), color = "secondary")
    })

    # Pipeline graph (simplified ASCII → HTML)
    output$pipeline_graph <- renderUI({
      status <- get_pipeline_nodes_status()
      nodes_html <- paste(
        lapply(status, function(n) {
          icon <- switch(n$status,
            "done"    = '<i class="fas fa-check-circle" style="color:#28a745"></i>',
            "running" = '<i class="fas fa-spinner fa-spin" style="color:#ffc107"></i>',
            "pending" = '<i class="fas fa-clock" style="color:#6c757d"></i>',
            "error"   = '<i class="fas fa-exclamation-circle" style="color:#dc3545"></i>'
          )
          sprintf(
            '<div class="pipeline-node"><span class="node-status">%s</span> <span class="node-name">%s</span> <span class="node-detail">%s</span></div>',
            icon, n$name, n$detail %||% ""
          )
        }),
        collapse = ""
      )
      HTML(sprintf(
        '<div class="pipeline-graph">%s</div>',
        nodes_html
      ))
    })

    # Activity log
    output$activity_log <- renderUI({
      log <- get_recent_activity(n = 8)
      if (nrow(log) == 0) return(tags$p(class = "text-muted", "No activity yet."))
      items <- lapply(seq_len(nrow(log)), function(i) {
        tags$div(
          class = "activity-item",
          tags$span(class = "activity-time", log$time[i]),
          tags$span(class = "activity-event", log$event[i])
        )
      })
      do.call(tagList, items)
    })

    # Dataset table
    output$dataset_table <- DT::renderDataTable({
      ds <- get_dataset_summary()
      DT::datatable(
        ds,
        options = list(pageLength = 10, searching = FALSE, lengthChange = FALSE),
        rownames = FALSE,
        escape = FALSE
      )
    })
  })
}
