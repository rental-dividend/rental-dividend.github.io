# Repeat-sales house price index (OLS, Bailey-Muth-Nourse 1963)
#   log(P_sell) - log(P_buy) = sum_t beta_t * D_t + e,
#   D_t = +1 in the year of sale, -1 in the year of purchase, 0 otherwise
sales <- read.csv("data/DataAmsRepeatSales.csv")
rpi   <- read.csv("data/AmsRPI.csv", fileEncoding = "UTF-8-BOM")[, c("X", "RPI")]
names(rpi)[1] <- "year"

sales <- subset(sales, Stad == "Amsterdam" & duplicate == 0 & price > 0 &
                  year >= 1840 & year <= 1979)
sales <- merge(sales, rpi, by = "year", all.x = TRUE)
# Annual index: transactions are ordered by property and year only. Several
# transactions of one property within a year keep the order left by merge(),
# as in the authors' procedure (see code/04_checks.R for the alternative).
sales_dated <- sales[order(sales$propid, sales$year, sales$month, sales$day), ]
sales <- sales[order(sales$propid, sales$year), ]

# Pair each transaction with the previous one of the same property
make_pairs <- function(s) {
  buy <- s[-nrow(s), ]
  sell <- s[-1, ]
  p <- data.frame(same = sell$propid == buy$propid,
                  buyyear = buy$year, selyear = sell$year,
                  dlnp = log(sell$price) - log(buy$price),
                  dlnrpi = log(sell$RPI) - log(buy$RPI),
                  type = sell$appraisal - buy$appraisal)
  subset(p, same & selyear > buyyear)
}
pairs <- make_pairs(sales)
n_candidates <- nrow(pairs)

# Outlier rule: rent-adjusted log price change within (-limit, limit)
estimate_index <- function(pairs, limit = 1.95, type_control = FALSE) {
  p <- pairs[abs(pairs$dlnp - pairs$dlnrpi) < limit, ]
  years <- 1841:1979                       # 1840 is the omitted base year
  D <- outer(p$selyear, years, "==") - outer(p$buyyear, years, "==")
  colnames(D) <- years
  X <- if (type_control) cbind(D, type = p$type) else D  # appraisal vs. sale
  fit <- lm.fit(X, p$dlnp)
  b <- fit$coefficients
  list(index = data.frame(Year = 1899:1979,
                          HPI = 100 * exp(b[as.character(1899:1979)])),
       n_used = nrow(p), n_dropped = nrow(pairs) - nrow(p))
}
price <- estimate_index(pairs)
cat(sprintf("Price pairs: %d candidates, %d used, %d outliers dropped\n",
            n_candidates, price$n_used, price$n_dropped))
write.csv(price$index, "output/price_index.csv", row.names = FALSE)
