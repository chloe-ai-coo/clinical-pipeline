# Clinical Trial Analytics Pipeline

> **SDTM → Data Cut → ADaM → TLF → Submission**

A modular, auditable, open-source R pipeline for clinical trial data analysis and regulatory submission.

## Architecture

```
SDTM Source
    │
    ▼
┌─────────────┐
│  datacutr   │  Date Cut + Population Cut
└──────┬──────┘
       ▼
┌─────────────┐
│  admiral    │  ADaM Variable Derivation
└──────┬──────┘
       ▼
┌─────────────┐
│  metacore   │  Metadata & Labels
└──────┬──────┘
       ▼
┌─────────────┐
│  chevron    │  TLF Generation
└──────┬──────┘
       ▼
┌─────────────┐
│  xportr     │  XPT Export (FDA/NMPA)
└─────────────┘
```

## Modules

| Module | Tool | Responsibility |
|--------|------|----------------|
| **M0 · Ingest** | haven + spotcheck | Load SDTM, validate |
| **M1 · Data Cut** | datacutr | Date Cut + Population Cut |
| **M2 · ADaM** | admiral | Variable derivation |
| **M3 · Metadata** | metacore | Labels, formats, trace |
| **M4 · TLF** | chevron + tfrmt | Tables, listings, figures |
| **M5 · Exploration** | teal | Interactive review |
| **M6 · Submit** | xportr | XPT export |
| **M7 · Audit** | pointblank + targets | Audit trail |

## Frontend (Shiny Dashboard)

7-tab interactive UI built with `bs4Dash`:

- **Dashboard** — KPI cards, pipeline status, activity log
- **Data Cut** — Configure cutoff date, population rules, preview
- **ADaM** — Dataset status, QC warnings, derivation preview
- **TLFs** — Table list, HTML preview, RTF/PDF export
- **Exploration** — teal interactive data explorer
- **Audit Trail** — Event log, data lineage, run comparison
- **Submission** — XPT validation, manifest, package download

## Quick Start

```r
# Install dependencies
source("start.R")

# Or manually
shiny::runApp("app.R", port = 3838, launch.browser = TRUE)
```

## Project Structure

```
clinical-pipeline/
├── app.R                 # Shiny entry point
├── start.R               # Quick start script
├── R/
│   ├── mod_overview.R    # Dashboard module
│   ├── mod_datacut.R     # Data cut module
│   ├── mod_adam.R        # ADaM module
│   ├── mod_tlfs.R        # TLF module
│   ├── mod_teal.R        # Exploration module
│   ├── mod_audit.R       # Audit trail module
│   ├── mod_submit.R      # Submission module
│   └── utils_pipeline.R  # Pipeline utilities
├── config/
│   └── cut_config.yml    # Cut configuration
├── www/
│   └── custom.css        # Custom styles
├── targets/              # Pipeline nodes
├── scripts/              # admiral scripts
├── tlfs/                 # TLF output
├── output/               # XPT output
└── reports/              # Audit reports
```

## Key Packages

| Package | Purpose |
|---------|---------|
| [admiral](https://pharmaverse.github.io/admiral/) | ADaM dataset creation |
| [datacutr](https://insightsengineering.github.io/datacutr/) | Data cutting (date + population) |
| [chevron](https://insightsengineering.github.io/chevron/) | TLF templates |
| [teal](https://insightsengineering.github.io/teal/) | Interactive exploration |
| [xportr](https://insightsengineering.github.io/xportr/) | XPT file export |
| [metacore](https://pharmaverse.github.io/metacore/) | Metadata management |
| [targets](https://books.ropensci.org/targets/) | Pipeline orchestration |

## Regulatory Compliance

- **21 CFR Part 11** — Full audit trail for every data cut
- **SAP Traceability** — Population rules linked to SAP versions
- **Reproducibility** — targets pipeline ensures deterministic rebuilds
- **Data Integrity** — pointblank + validate quality checks

## License

MIT
