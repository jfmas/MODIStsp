#!/usr/bin/env Rscript
# ---------------------------------------------------------------------------
# Standalone check of the new MODIStsp CMR + Earthdata Cloud download backend.
#
# Prerequisite: an Earthdata Login bearer token, available either as the
# EARTHDATA_TOKEN environment variable (e.g. added to ~/.Renviron) or passed
# as the first command-line argument.
#
# Usage:
#   Rscript tools/test_download.R
#   Rscript tools/test_download.R "eyJ0eXA...your_token"
#
# It downloads ONE real MOD13Q1 granule (tile h18v04, one date) into a
# temporary folder and reports success / a clear error. No full package
# install (or geojsonio) required — it only sources the download-layer files.
# ---------------------------------------------------------------------------

suppressMessages({
  library(stringr)
  library(stats)
  library(httr2)
})

# Resolve the package root (this script lives in <root>/tools/)
args  <- commandArgs(trailingOnly = FALSE)
fileA <- sub("^--file=", "", args[grep("^--file=", args)])
root  <- if (length(fileA)) {
  normalizePath(file.path(dirname(fileA), ".."))
} else {
  normalizePath(".")
}

for (f in c("get_mod_granules_cmr", "get_mod_dirs",
            "get_mod_filenames", "MODIStsp_download")) {
  source(file.path(root, "R", paste0(f, ".R")))
}
# Minimal stub for the messaging helper used by MODIStsp_download
process_message <- function(x, v) if (isTRUE(v)) message(x)

# Token: CLI arg wins, else environment variable
cli_args <- commandArgs(trailingOnly = TRUE)
token <- if (length(cli_args) >= 1 && nzchar(cli_args[1])) {
  cli_args[1]
} else {
  Sys.getenv("EARTHDATA_TOKEN")
}

if (!nzchar(token)) {
  stop("No token found. Set EARTHDATA_TOKEN (e.g. in ~/.Renviron) or pass it ",
       "as the first argument.", call. = FALSE)
}
cat(sprintf("Token detected (length %d chars).\n", nchar(token)))

# --- 1. Discovery (public CMR, no auth) -----------------------------------
http <- "https://e4ftl01.cr.usgs.gov/MOLT/MOD13Q1.061/"
cat("Querying CMR for MOD13Q1 h18v04, 2020.06.09 ...\n")
ml <- get_mod_filenames(http, "http", n_retries = 3, date_dir = "2020.06.09",
                        v = 4, h = 18, tiled = 1,
                        out_folder_mod = tempdir(), gui = FALSE)
if (length(ml) == 0) stop("No granule found via CMR (unexpected).", call. = FALSE)
urls <- attr(ml, "urls")
cat("  -> granule:", ml[1], "\n")

# --- 2. Authenticated download --------------------------------------------
outdir <- file.path(tempdir(), "mstp_dl_test")
dir.create(outdir, showWarnings = FALSE)
cat("Downloading to", outdir, "...\n")

t0 <- Sys.time()
MODIStsp_download(ml, out_folder_mod = outdir, download_server = "http",
                  urls = urls, n_retries = 3, use_aria = FALSE,
                  date_dir = "2020.06.09", year = "2020", DOY = "161",
                  token = token, sens_sel = "Terra",
                  date_name = "2020_06_09", gui = FALSE, verbose = TRUE)

f <- file.path(outdir, ml[1])
sz <- file.info(f)$size
cat(sprintf("\nSUCCESS: downloaded %s (%.1f MB) in %.0f s\n",
            basename(f), sz / 1e6, as.numeric(Sys.time() - t0, units = "secs")))
cat("The new Earthdata Cloud download backend works end to end.\n")
