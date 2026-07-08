# tools/ — helper scripts (not part of the R package)

Convenience scripts added while migrating the download backend to the NASA
CMR + Earthdata Cloud. They are excluded from the package build via
`.Rbuildignore`.

## Earthdata token (needed for downloads)

Downloads now use an **Earthdata Login bearer token** instead of
username/password (NASA retired the LP DAAC Data Pool for MODIS on
2025-06-30). Generate one at <https://urs.earthdata.nasa.gov/> → *Generate
Token*, authorize **"LP DAAC Data"** under your profile → *Applications*, and
store it in `~/.Renviron`:

```
EARTHDATA_TOKEN=eyJ0eXA...your_token
```

R (and MODIStsp) picks it up automatically via `Sys.getenv("EARTHDATA_TOKEN")`.

## Scripts

| Script | What it does |
|--------|--------------|
| `test_download.R` | Downloads one real MOD13Q1 granule to verify the CMR + token backend end to end. `Rscript tools/test_download.R` |
| `example_run.R` | Template `MODIStsp()` run (edit product/tiles/dates/output). `Rscript tools/example_run.R` |
| `backup_to_github.sh` | Push this repo to your private GitHub backup. `bash tools/backup_to_github.sh` |
