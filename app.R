# Entry point for Posit Connect Cloud.
# Loads the package from source (no install needed), then launches the app.
pkgload::load_all(export_all = FALSE, helpers = FALSE, attach_helpers = FALSE)

# Dependency hints so rsconnect::writeManifest() records every package the app
# needs. This block never runs.
if (FALSE) {
  library(shiny); library(bslib); library(googlesheets4); library(dplyr)
  library(tidyr); library(lubridate); library(plotly); library(htmlwidgets)
  library(RColorBrewer)
}

run_app()
