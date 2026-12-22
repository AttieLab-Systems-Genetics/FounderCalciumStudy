# https://connect.doit.wisc.edu/FounderCalciumStudy/

# Ensure pak and renv are installed
if (!requireNamespace("pak", quietly = TRUE)) install.packages("pak")
if (!requireNamespace("renv", quietly = TRUE)) install.packages("renv")
#renv::install("byandell/foundr")
#renv::install("byandell/foundrShiny")
#renv::snapshot()
#renv::record("byandell/foundr")
#renv::record("byandell/foundrShiny")

# Install CRAN and GitHub packages with pak
pak::pak(c("plotly", "markdown", "cowplot", "ggdendro"))
pak::pak(c("byandell/foundr", "byandell/foundrShiny"))
options(shiny.sanitize.errors = FALSE)

traitData <- read.csv("traitData.csv")
traitStats <- read.csv("traitStats.csv")
traitSignal <- read.csv("traitSignal.csv")
customSettings <- list(
  help = "help.md",
  dataset = c(
    calcium = "Calcium traits",
    protein = "Islet proteins",
    basal = "Basal calcium",
    uploaded = "Uploaded"))

################################################################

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
  foundrShiny::foundrServer("foundr",
               traitData, traitSignal, traitStats,
               customSettings)
  # Allow reconnect with Shiny Server.
  session$allowReconnect(TRUE)
}

shiny::shinyApp(ui = ui, server = server)
