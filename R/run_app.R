#' Run the Behavior Tracker dashboard
#'
#' Works with Google Sheets shared as "Anyone with the link can view".
#' For private Sheets, replace `gs4_deauth()` with `googlesheets4::gs4_auth()`.
#'
#' @return A Shiny app object.
#' @export
run_app <- function() {
  gs4_deauth()
  shinyApp(ui = app_ui(), server = app_server)
}
