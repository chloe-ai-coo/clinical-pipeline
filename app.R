# =============================================================================
# Clinical Trial Analytics Pipeline — Shiny Frontend
# =============================================================================

library(shiny)
library(bs4Dash)
library(shinyjs)
library(waiter)
library(DT)
library(yaml)
library(dplyr)
library(gargoyle)

# --- Module sources ---
source("R/mod_overview.R")
source("R/mod_datacut.R")
source("R/mod_adam.R")
source("R/mod_tlfs.R")
source("R/mod_audit.R")
source("R/mod_submit.R")
source("R/mod_teal.R")
source("R/utils_pipeline.R")

# --- UI ---
ui <- bs4DashPage(
  title = "Clinical Pipeline",
  sidebar = bs4Sidebar(
    width = 260,
    bs4SidebarMenu(
      id = "sidebar",
      bs4SidebarHeader("Pipeline"),
      bs4MenuItem("Dashboard",   tabName = "overview",  icon = icon("chart-line")),
      bs4MenuItem("Data Cut",    tabName = "datacut",   icon = icon("scissors")),
      bs4MenuItem("ADaM",        tabName = "adam",       icon = icon("cogs")),
      bs4MenuItem("TLFs",        tabName = "tlfs",       icon = icon("table")),
      bs4MenuItem("Exploration", tabName = "teal",       icon = icon("search")),
      bs4SidebarHeader("Output"),
      bs4MenuItem("Audit Trail", tabName = "audit",      icon = icon("history")),
      bs4MenuItem("Submission",  tabName = "submit",     icon = icon("box")),
      tags$hr(),
      tags$div(
        class = "sidebar-study-info",
        tags$small(tags$strong("Study:"), textOutput("study_id_inline", inline = TRUE)),
        tags$small(tags$strong("SAP:"),   textOutput("sap_ver_inline",  inline = TRUE)),
        tags$small(tags$strong("Cut:"),   textOutput("cut_date_inline", inline = TRUE))
      )
    )
  ),
  body = bs4Body(
    use_waiter(),
    use_gargoyle(),
    useShinyjs(),

    tags$head(tags$link(rel = "stylesheet", href = "custom.css")),

    # --- Overview ---
    bs4TabItems(
      bs4TabItem(
        tabName = "overview",
        mod_overview_ui("overview")
      ),
      # --- Data Cut ---
      bs4TabItem(
        tabName = "datacut",
        mod_datacut_ui("datacut")
      ),
      # --- ADaM ---
      bs4TabItem(
        tabName = "adam",
        mod_adam_ui("adam")
      ),
      # --- TLFs ---
      bs4TabItem(
        tabName = "tlfs",
        mod_tlfs_ui("tlfs")
      ),
      # --- Teal ---
      bs4TabItem(
        tabName = "teal",
        mod_teal_ui("teal")
      ),
      # --- Audit ---
      bs4TabItem(
        tabName = "audit",
        mod_audit_ui("audit")
      ),
      # --- Submit ---
      bs4TabItem(
        tabName = "submit",
        mod_submit_ui("submit")
      )
    )
  ),
  footer = bs4Footer(
    tags$small("Clinical Pipeline v0.1 — Powered by admiral + datacutr + chevron + xportr")
  )
)

# --- Server ---
server <- function(input, output, session) {

  # Global reactive: pipeline status
  pipeline_status <- reactivePoll(
    intervalMillis = 5000,
    session = session,
    checkFunc = function() {
      # In production: read _targets/meta/ for latest state
      # Placeholder: return current timestamp
      Sys.time()
    },
    valueFunc = function() {
      get_pipeline_status()
    }
  )

  # Sidebar info
  output$study_id_inline <- renderText("XYZ-2025-001")
  output$sap_ver_inline  <- renderText("v2.1")
  output$cut_date_inline <- renderText({
    cfg <- get_cut_config()
    cfg$cutoff_date %||% "Not set"
  })

  # --- Module servers ---
  mod_overview_server("overview", pipeline_status = pipeline_status)
  mod_datacut_server("datacut")
  mod_adam_server("adam")
  mod_tlfs_server("tlfs")
  mod_teal_server("teal")
  mod_audit_server("audit")
  mod_submit_server("submit")

  # --- Pipeline triggers ---
  observeEvent(input$sidebar, {
    # Refresh data when switching tabs
    invalidateLater(1000, session)
  })
}

# --- Launch ---
shinyApp(ui, server)
