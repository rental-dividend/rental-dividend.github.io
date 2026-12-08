# Reconciliation checks: how much do single choices move the results?
check <- function(label, p = price, net = yields$NetYield, spread = 0) {
  g <- diff(log(p$index$HPI))
  tot <- g + log(1 + net)
  data.frame(Specification = label, Pairs = p$n_used,
             CapGain = 100 * mean(g), CapGainSD = 100 * sd(g),
             TotalReturn = 100 * mean(tot), RealReturn = 100 * mean(tot - infl),
             Sharpe = (mean(tot) - bond - spread) / sd(tot))
}
checks <- rbind(
  check("Baseline"),
  check("Same-year sales ordered by exact date",
        estimate_index(make_pairs(sales_dated))),
  check("Control for appraisal/sale type",
        estimate_index(pairs, type_control = TRUE)),
  check("Sharpe ratio minus 0.31 pp (as in authors' code)", spread = 0.0031),
  check("Outlier limit 1.50", estimate_index(pairs, 1.50)),
  check("Outlier limit 2.50", estimate_index(pairs, 2.50)),
  check("Other costs 25%", net = net_yield(yields, 0.25)),
  check("Other costs 35%", net = net_yield(yields, 0.35)))
out <- checks; out[3:7] <- round(out[3:7], 3)
cat("\nChecks:\n"); print(out, row.names = FALSE)
write.csv(out, "output/checks.csv", row.names = FALSE)
