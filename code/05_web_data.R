# Writes the replication results into the website (index.html).
# Runs after scripts 01-04 and replaces the block between the DATA markers,
# so every number in the charts comes from this code. Base R only.
if (file.exists("index.html")) {
  macro <- read.csv("data/AmsMacro.csv")
  infl  <- diff(log(macro$CPI[macro$Year %in% 1899:1979]))
  g     <- diff(log(price$index$HPI))

  num <- function(x) ifelse(is.na(x), "null", sprintf("%.15g", x))
  obj <- function(df) {
    cols <- lapply(names(df), function(n) {
      v <- df[[n]]
      v <- if (is.character(v) || is.factor(v)) paste0("\"", v, "\"") else num(v)
      paste0("\"", n, "\":", v)
    })
    paste0("[", paste0("{", do.call(paste, c(cols, sep = ",")), "}", collapse = ","), "]")
  }

  series <- data.frame(year = yields$Year, g = g, infl = infl,
                       gross = yields$GrossYield, tax = yields$TaxRate,
                       vac = yields$VacancyRate)
  chk <- out[, c("Pairs", "RealReturn", "Sharpe")]
  rep_web <- cmp

  block <- paste0("const DATA = {\"series\":", obj(series),
                  ",\"checks\":", obj(chk),
                  ",\"rep\":", obj(rep_web), "};")

  html  <- readLines("index.html", encoding = "UTF-8", warn = FALSE)
  start <- which(html == "/* DATA_START */")
  end   <- which(html == "/* DATA_END */")
  stopifnot(length(start) == 1, length(end) == 1, end > start)
  html  <- c(html[1:start], block, html[end:length(html)])
  writeLines(html, "index.html", useBytes = TRUE)
  cat("Website data written to index.html\n")
}
