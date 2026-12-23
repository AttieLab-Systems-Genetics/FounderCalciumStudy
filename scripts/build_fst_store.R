#!/usr/bin/env Rscript
# Build the local staged FST store for FounderCalciumStudy using foundr + dataStore.
# Run from the FounderCalciumStudy repository root:
#   Rscript scripts/build_fst_store.R

if (!requireNamespace("foundr", quietly = TRUE)) {
  stop("Package 'foundr' is required. Install from byandell-sysgen/foundr.")
}

out_dir <- Sys.getenv("FOUNDER_STAGING_DIR", unset = "staging/FounderCalciumStudy")

if (file.exists("traitObject.rds")) {
  obj <- readRDS("traitObject.rds")
  traitData   <- obj$Data
  traitSignal <- obj$Signal
  traitStats  <- obj$Stats
} else if (file.exists("deployCalcium/traitData.rds")) {
  traitData   <- readRDS("deployCalcium/traitData.rds")
  traitSignal <- readRDS("deployCalcium/traitSignal.rds")
  traitStats  <- readRDS("deployCalcium/traitStats.rds")
} else {
  stop("Could not find traitObject.rds or deployCalcium/trait*.rds in ", getwd())
}

datasets <- c(
  calcium = "Calcium traits",
  protein = "Islet proteins",
  basal   = "Basal calcium"
)

help_path <- if (file.exists("deployCalcium/help.md")) {
  "deployCalcium/help.md"
} else {
  NULL
}

foundr::foundr_build_fst_store(
  traitData   = traitData,
  traitSignal = traitSignal,
  traitStats  = traitStats,
  traitModule = NULL,
  datasets    = datasets,
  help_path   = help_path,
  out_dir     = out_dir,
  compress    = 50
)

message("Staged FST store written to: ", normalizePath(out_dir, mustWork = FALSE))
