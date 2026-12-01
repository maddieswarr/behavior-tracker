app_server <- function(input, output, session) {

  # Read data when the button is pressed
  sheet_data <- eventReactive(input$load, {
    req(nzchar(trimws(input$sheet_url)))
    withProgress(message = "Reading Google Sheet...", value = 0.5, {
      tryCatch(
        read_behavior_sheet(trimws(input$sheet_url), input$sheet_tab),
        error = function(e) {
          showNotification(paste("Could not load Sheet:", conditionMessage(e)),
                           type = "error", duration = 10)
          NULL
        }
      )
    })
  })

  # Populate controls after data loads
  observeEvent(sheet_data(), {
    d <- sheet_data()
    req(d)
    beh <- setdiff(names(d), "Date")
    updateDateRangeInput(session, "date_range",
                         start = min(d$Date), end = max(d$Date),
                         min = min(d$Date), max = max(d$Date))
    updateSelectizeInput(session, "behaviors", choices = beh, selected = beh)
  })

  observeEvent(input$all_beh, {
    d <- sheet_data(); req(d)
    updateSelectizeInput(session, "behaviors", selected = setdiff(names(d), "Date"))
  })
  observeEvent(input$no_beh, {
    updateSelectizeInput(session, "behaviors", selected = character(0))
  })

  # Daily totals per behavior. The rolling average is computed on ALL dates first
  # and only then cut to the chosen range.
  daily <- reactive({
    d <- sheet_data()
    req(d, input$date_range, input$behaviors)
    d %>%
      select(Date, all_of(input$behaviors)) %>%
      pivot_longer(-Date, names_to = "Behavior", values_to = "Count") %>%
      filter(!is.na(Count)) %>%
      group_by(Behavior, Date) %>%
      summarise(Count = sum(Count), .groups = "drop") %>%
      arrange(Behavior, Date) %>%
      group_by(Behavior) %>%
      mutate(Trend = roll_mean(Count)) %>%
      ungroup() %>%
      filter(Date >= input$date_range[1], Date <= input$date_range[2])
  })

  output$plot <- renderPlotly({
    validate(
      need(input$load > 0, "Enter a Google Sheet URL and click \"Load / refresh data\"."),
      need(!is.null(sheet_data()), "Sheet could not be loaded."),
      need(length(input$behaviors) > 0, "Select at least one behavior."),
      need(nrow(daily()) > 0, "No data in the selected date range.")
    )

    df <- daily()
    beh_levels <- input$behaviors
    pal <- setNames(
      colorRampPalette(RColorBrewer::brewer.pal(8, "Dark2"))(length(beh_levels)),
      beh_levels
    )

    p <- plot_ly()
    for (b in beh_levels) {
      d <- df[df$Behavior == b, ]
      if (nrow(d) == 0) next
      col <- unname(pal[b])

      # Daily counts: dots + thin connecting line
      p <- add_trace(
        p, data = d, x = ~Date, y = ~Count,
        type = "scatter", mode = "lines+markers",
        name = b, legendgroup = b, showlegend = TRUE,
        line = list(color = col, width = 1),
        marker = list(color = col, size = 7),
        text = ~paste0("<b>", b, "</b><br>", format(Date, "%b %d, %Y"),
                       "<br>Count: ", Count),
        hoverinfo = "text"
      )

      # Optional rolling average: thicker line, no dots
      if (isTRUE(input$trend) && any(!is.na(d$Trend))) {
        dt <- d[!is.na(d$Trend), ]
        p <- add_trace(
          p, data = dt, x = ~Date, y = ~Trend,
          type = "scatter", mode = "lines",
          name = paste0(b, " (", ROLL_WINDOW, "-day avg)"),
          legendgroup = b, showlegend = FALSE,
          line = list(color = col, width = 4),
          text = ~paste0("<b>", b, "</b><br>", format(Date, "%b %d, %Y"),
                         "<br>", ROLL_WINDOW, "-day avg: ", round(Trend, 2)),
          hoverinfo = "text"
        )
      }
    }

    p %>%
      layout(
        xaxis = list(title = "Date", type = "date"),
        yaxis = list(title = "Count", rangemode = "tozero"),
        hovermode = "closest",
        hoverdistance = 25,
        legend = list(title = list(text = "Behavior"))
      ) %>%
      config(displaylogo = FALSE) %>%
      onRender(highlight_js)
  })
}
