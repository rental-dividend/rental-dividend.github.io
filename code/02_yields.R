# Gross yields, tax rates and net yields
d <- read.csv("data/DataAmsterdamInput.csv")
macro <- read.csv("data/AmsMacro.csv")

y <- subset(d, Y >= 1900 & Y <= 1979 & Plaats == "Amsterdam" &
              GrossYieldFinal > 0 & Price > 0 & RentAll > 0)
n_yield_raw <- nrow(y)

# Outliers relative to the annual median (log yield +/-1.386, log price +/-2.198).
# Note: the paper describes a rent filter, the published results use a price filter.
y$med_yield <- ave(y$GrossYieldFinal, y$Y, FUN = median)
y$med_price <- ave(y$Price, y$Y, FUN = median)
y <- y[abs(log(y$GrossYieldFinal) - log(y$med_yield)) < 1.386 &
         abs(log(y$Price) - log(y$med_price)) < 2.198, ]
cat(sprintf("Yields: %d candidates, %d used, %d outliers dropped\n",
            n_yield_raw, nrow(y), n_yield_raw - nrow(y)))

# Portfolio gross yield: sum of rents / sum of prices, by year
ratio_by_year <- function(data, num, den) {
  data <- data[which(data[[num]] > 0 & data[[den]] > 0), ]
  s <- rowsum(data[, c(num, den)], data$Y)
  data.frame(Year = as.numeric(rownames(s)), ratio = s[[num]] / s[[den]])
}
gross <- ratio_by_year(y, "Rent", "Price")
names(gross)[2] <- "GrossYield"

# Tax rate (taxes / rent). From 1923: property-level data, outliers removed.
tx <- y[which(y$TaxFrac > 0 & y$Y > 1921), ]
tx$med_tax <- ave(tx$TaxFrac, tx$Y, FUN = median)
tx <- tx[abs(log(tx$TaxFrac) - log(tx$med_tax)) < 1.38, ]
tax <- ratio_by_year(tx, "Taks", "Rent")
names(tax)[2] <- "TaxRate"

s <- merge(macro[macro$Year %in% 1900:1979, ], gross, by = "Year", all.x = TRUE)
s <- merge(s, tax, by = "Year", all.x = TRUE)
stopifnot(nrow(s) == 80, !anyNA(s$GrossYield))
# Before 1923: tax index rescaled to a level of 13% in 1923 (authors' calibration)
early <- s$Year < 1923
s$TaxRate[early] <- s$TaxIndex[early] / s$TaxIndex[s$Year == 1923] * 0.13
stopifnot(!anyNA(s$TaxRate))

# Net yield = gross yield * (1 - taxes - vacancies - other costs)
net_yield <- function(s, cost = 0.30) s$GrossYield * (1 - s$TaxRate - s$VacancyRate - cost)
s$NetYield <- net_yield(s)
yields <- s
write.csv(yields, "output/yields.csv", row.names = FALSE)
