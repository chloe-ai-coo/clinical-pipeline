# =============================================================================
# Pipeline Utilities — targets interaction, status, config
# =============================================================================

#' Get pipeline status from targets
get_pipeline_status <- function() {
  # In production: read _targets/meta/ directory
  # For now, return placeholder
  list(
    running = FALSE,
    last_run = Sys.time(),
    status = "idle"
  )
}

#' Get pipeline node statuses
get_pipeline_nodes_status <- function() {
  # In production: parse _targets/meta/names and _targets/meta/process
  list(
    list(name = "ingest",    status = "done",   detail = "5 SDTM domains loaded"),
    list(name = "datacut",   status = "done",   detail = "Cut-off: 2025-06-30"),
    list(name = "adsl",      status = "done",   detail = "320 rows x 45 vars"),
    list(name = "adae",      status = "done",   detail = "1247 rows x 38 vars"),
    list(name = "adcm",      status = "done",   detail = "2103 rows x 22 vars"),
    list(name = "adlb",      status = "running", detail = "Processing..."),
    list(name = "adtte",     status = "pending", detail = "Waiting for ADLB"),
    list(name = "tlfs",      status = "pending", detail = "Waiting for ADaM"),
    list(name = "audit",     status = "pending", detail = "Waiting for TLFs"),
    list(name = "export",    status = "pending", detail = "Final step")
  )
}

#' Get cut configuration
get_cut_config <- function() {
  config_path <- "config/cut_config.yml"
  if (file.exists(config_path)) {
    return(read_yaml(config_path))
  }
  # Default config
  list(
    cutoff_date = "2025-06-30",
    populations = list(
      ITT    = list(name = "ITT",    rule = "~TRUE"),
      mITT   = list(name = "mITT",   rule = '~TRT01P != "" & !is.na(AVAL01)'),
      Safety = list(name = "Safety", rule = '~TRT01A != ""'),
      PP     = list(name = "PP",     rule = '~PPROTFL == "Y"')
    )
  )
}

#' Get subject count
get_subject_count <- function() {
  # In production: read from targets pipeline output
  320
}

#' Get record count
get_record_count <- function() {
  12847
}

#' Get dataset summary
get_dataset_summary <- function() {
  data.frame(
    Dataset = c("dm", "ae", "cm", "lb", "ae_rel"),
    Domain  = c("Demographics", "Adverse Events", "Concomitant Medications",
                "Laboratory", "AE Relationship"),
    Rows    = c(320, 1247, 2103, 12847, 456),
    Status  = c("Loaded", "Loaded", "Loaded", "Loaded", "Loaded"),
    check.names = FALSE
  )
}

#' Get recent activity log
get_recent_activity <- function(n = 10) {
  data.frame(
    time = c("12:05", "11:58", "11:30", "10:45", "10:30", "09:15"),
    event = c(
      "Data cut completed (mITT: 280 subjects)",
      "ADSL derivation started",
      "QC: ADAE 3 warnings",
      "Loaded 5 SDTM domains",
      "Pipeline started",
      "Config loaded: cut_config.yml"
    ),
    stringsAsFactors = FALSE
  )
}

#' Run targets pipeline (async)
run_pipeline <- function(target = NULL, background = TRUE) {
  cmd <- if (!is.null(target)) {
    sprintf("targets::tar_make('%s')", target)
  } else {
    "targets::tar_make()"
  }

  if (background) {
    callr::r_bg(
      function(cmd) eval(parse(text = cmd)),
      args = list(cmd = cmd),
      supervise = TRUE
    )
  } else {
    eval(parse(text = cmd))
  }
}

#' Get pipeline graph (mermaid syntax)
get_pipeline_mermaid <- function() {
  "
graph LR
    A[dm.xpt] --> D[datacutr]
    B[ae.xpt] --> D
    C[cm.xpt] --> D
    D --> E[adsl]
    D --> F[adae]
    E --> G[chevron]
    F --> G
    G --> H[TLFs]
    H --> I[xportr]
    I --> J[.xpt files]
  "
}
