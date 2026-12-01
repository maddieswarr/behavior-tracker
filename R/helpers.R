# Number of school days in the rolling average
ROLL_WINDOW <- 10

# Convert whatever googlesheets4 gave us for the date column into a Date vector
parse_dates <- function(x) {
  if (is.list(x)) {
    x <- vapply(x, function(v) if (length(v) == 0) NA_character_ else as.character(v[[1]]),
                character(1))
  }
  if (inherits(x, "Date")) return(x)
  if (inherits(x, "POSIXt")) return(as.Date(x))
  if (is.numeric(x)) return(as.Date(x, origin = "1899-12-30"))
  as.Date(parse_date_time(as.character(x),
                          orders = c("Ymd HMS", "Ymd", "mdY", "mdy"),
                          quiet = TRUE))
}

# Read the Sheet, keep only Date + numeric behavior columns, drop rows w/o a date
read_behavior_sheet <- function(url, tab = "") {
  raw <- if (nzchar(trimws(tab))) {
    range_read(url, sheet = trimws(tab), na = c("", "NA"))
  } else {
    range_read(url, na = c("", "NA"))
  }

  date_col <- names(raw)[tolower(trimws(names(raw))) == "date"]
  if (length(date_col) == 0) stop("No column named 'Date' was found in the Sheet.")
  date_col <- date_col[1]

  behavior_cols <- setdiff(names(raw)[vapply(raw, is.numeric, logical(1))], date_col)
  if (length(behavior_cols) == 0) stop("No numeric behavior columns were found.")

  out <- raw[, behavior_cols, drop = FALSE]
  out$Date <- parse_dates(raw[[date_col]])
  out <- out[!is.na(out$Date), c("Date", behavior_cols)]
  if (nrow(out) == 0) stop("No rows with a valid date were found.")
  as_tibble(out)
}

# Trailing rolling mean over the last `k` recorded school days.
# NA until a full window of `k` days is available.
roll_mean <- function(x, k = ROLL_WINDOW) {
  n <- length(x)
  vapply(seq_len(n), function(i) if (i < k) NA_real_ else mean(x[(i - k + 1):i]),
         numeric(1))
}

# JS: click a dot/line to highlight that behavior (its daily line AND trend line).
# Click it again, or double-click the plot, to reset.
highlight_js <- "
function(el) {
  var selected = null;
  function isTrend(t) { return t.mode === 'lines'; }
  function apply(group) {
    var op = [], w = [], ms = [];
    el.data.forEach(function(t) {
      var on = (group === null) || (t.legendgroup === group);
      op.push(on ? 1 : 0.12);
      if (isTrend(t)) { w.push(on && group !== null ? 6 : 4); ms.push(1); }
      else            { w.push(on && group !== null ? 2 : 1); ms.push(on && group !== null ? 10 : 7); }
    });
    Plotly.restyle(el, {opacity: op, 'line.width': w, 'marker.size': ms});
  }
  el.on('plotly_click', function(d) {
    var g = el.data[d.points[0].curveNumber].legendgroup;
    selected = (selected === g) ? null : g;
    apply(selected);
  });
  el.on('plotly_doubleclick', function() { selected = null; apply(null); });
}
"
