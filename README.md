# behavior-tracker

Shiny dashboard for daily behavior counts stored in a Google Sheet.

```r
# local development
install.packages(c("devtools", "pkgload"))
devtools::load_all()
run_app()
```

## Deploy to Posit Connect Cloud

1. `rsconnect::writeManifest()` (run from this folder; re-run whenever packages change)
2. Commit `app.R`, `manifest.json`, `DESCRIPTION`, `NAMESPACE`, `R/` and push to GitHub
3. In Connect Cloud: Publish -> Shiny -> pick the repo/branch -> primary file `app.R`
