#!/usr/bin/env Rscript
# ---------------------------------------------------------------------------
# Example MODIStsp run with the new NASA CMR + Earthdata Cloud backend.
# Copy this file and edit the marked parameters for your own area/product.
#
# Prerequisite: an Earthdata Login bearer token in ~/.Renviron:
#     EARTHDATA_TOKEN=eyJ0eXA...your_token
# (generate at https://urs.earthdata.nasa.gov/ -> Generate Token, and make
#  sure "LP DAAC Data" is authorized under your profile -> Applications).
# ---------------------------------------------------------------------------

library(MODIStsp)

# --- EDIT THESE ------------------------------------------------------------
product     <- "Vegetation_Indexes_16Days_1Km (M*D13A2)"  # see MODIStsp_get_prodlayers()
layers      <- c("EVI", "NDVI")                            # bands to extract
quality     <- "QA_usef"                                   # quality layer (or NULL)
start_date  <- "2020.06.01"
end_date    <- "2020.06.30"
# MODIS tiles of interest (h/v). h18v04 = western/central Europe.
tile_h      <- 18
tile_v      <- 4
out_folder  <- path.expand("~/MODIStsp_output")            # where GeoTIFFs go
# ---------------------------------------------------------------------------

# Discover product/layer names interactively if unsure:
#   MODIStsp_get_prodlayers("M*D13A2")

dir.create(out_folder, showWarnings = FALSE, recursive = TRUE)

MODIStsp(
  gui             = FALSE,
  selprod         = product,
  prod_version    = "061",
  sensor          = "Terra",
  bandsel         = layers,
  quality_bandsel = quality,
  start_date      = start_date,
  end_date        = end_date,
  spatmeth        = "tiles",
  start_x = tile_h, end_x = tile_h,
  start_y = tile_v, end_y = tile_v,
  output_proj     = "MODIS Sinusoidal",
  out_format      = "GTiff",
  out_folder      = out_folder,
  token           = Sys.getenv("EARTHDATA_TOKEN"),
  verbose         = TRUE,
  parallel        = FALSE
)

cat("\nDone. Outputs under:", out_folder, "\n")
