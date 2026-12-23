# https://connect.doit.wisc.edu/FounderCalciumStudy/
#
# Zero-data Shiny app backed by foundr + dataStore (local FST store or shared S3 bucket).
# Configure storage via FOUNDER_* and AWS_* environment variables (or Posit Connect Vars).
# Local smoke test from repo root (use an absolute path since Shiny sets wd to appDir):
#   FOUNDER_DATA_BACKEND=local FOUNDER_DATA_ROOT="$PWD/staging/FounderCalciumStudy" \
#     Rscript -e 'shiny::runApp("deployCalcium", port = 3838)'

library(shiny)
library(foundr)
library(foundrShiny)

options(shiny.sanitize.errors = FALSE)

# Prewarm small pinned metadata from S3 (no-op when FOUNDER_DATA_BACKEND = "local")
foundr::foundr_prewarm_on_boot()
store <- foundr::foundrStore()

customSettings <- list(
  help      = foundr::foundr_local_path("help.md", must_exist = FALSE),
  condition = "condition",
  group     = NULL,
  dataset   = readRDS(foundr::foundr_local_path("datasets.rds"))
)

title <- "Islet Calcium Study"

ui <- shiny::fluidPage(
  shiny::titlePanel(title),
  shiny::sidebarLayout(
    shiny::sidebarPanel(
      foundrShiny::foundrInput("foundr")
    ),
    shiny::mainPanel(
      foundrShiny::foundrOutput("foundr")
    )
  )
)

server <- function(input, output, session) {
  foundrShiny::foundrServer(
    "foundr",
    customSettings = customSettings,
    store = store
  )

  # Allow reconnect with Shiny Server / Posit Connect.
  session$allowReconnect(TRUE)
}

shiny::shinyApp(ui = ui, server = server)
