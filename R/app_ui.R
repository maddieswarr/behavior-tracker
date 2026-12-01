app_ui <- function() {
  page_sidebar(
    title = "Behavior Tracker",
    theme = bs_theme(version = 5, bootswatch = "flatly"),
    sidebar = sidebar(
      width = 340,
      textInput("sheet_url", "Google Sheet URL",
                placeholder = "https://docs.google.com/spreadsheets/d/..."),
      textInput("sheet_tab", "Tab name (optional)", placeholder = "Leave blank for first tab"),
      actionButton("load", "Load / refresh data", class = "btn-primary w-100"),
      hr(),
      dateRangeInput("date_range", "Date range", start = NULL, end = NULL),
      selectizeInput("behaviors", "Behaviors", choices = NULL, multiple = TRUE,
                     options = list(plugins = list("remove_button"),
                                    placeholder = "Select behaviors")),
      div(class = "d-flex gap-2 mb-3",
          actionButton("all_beh", "Select all", class = "btn-sm btn-outline-secondary"),
          actionButton("no_beh", "Clear", class = "btn-sm btn-outline-secondary")),
      hr(),
      checkboxInput("trend", paste0(ROLL_WINDOW, "-school-day rolling average (trend line)"),
                    value = TRUE),
      helpText("Dots are daily counts; the thin line connects them. ",
               "The thick line is the trailing ", ROLL_WINDOW, "-school-day average, ",
               "which starts once ", ROLL_WINDOW, " days of data exist for a behavior. ",
               "Click a dot or line to highlight that behavior; click again or ",
               "double-click the plot to reset.")
    ),
    card(
      full_screen = TRUE,
      card_header("Daily behavior counts"),
      plotlyOutput("plot", height = "560px")
    )
  )
}
