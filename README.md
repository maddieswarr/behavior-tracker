# behavior-tracker

Shiny dashboard to track daily behavior counts stored in a Google Sheet with the following structure:

```r
data.frame(
  Date = as.Date(character()),
  Behavior1 = integer(),
  Behavior2 = integer(),
  Behavior3 = integer(),
  Behavior4 = integer(),
  ...
)
```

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
