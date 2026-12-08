# Table 2 (Amsterdam columns) and figures
idx <- price$index                                   # 1899-1979
g   <- diff(log(idx$HPI))                            # log capital gain 1900-1979
ga  <- diff(idx$HPI) / head(idx$HPI, -1)             # simple capital gain
cpi <- read.csv("data/AmsMacro.csv")
cpi <- cpi$CPI[cpi$Year %in% 1899:1979]
infl <- diff(log(cpi))
s <- yields

tot   <- g + log(1 + s$NetYield)                     # log total return
tot_a <- ga + s$NetYield                             # arithmetic total return
bond  <- mean(log(1 + s$JordaBondYield))
sharpe <- (mean(tot) - bond) / sd(tot)

row <- function(label, geo, ari, real = NULL, sharpe = NA)
  data.frame(Series = label,
             GeoMean = 100 * mean(geo), GeoSD = 100 * sd(geo),
             AriMean = 100 * mean(ari), AriSD = 100 * sd(ari),
             RealMean = if (is.null(real)) NA else 100 * mean(real),
             RealSD = if (is.null(real)) NA else 100 * sd(real),
             Sharpe = sharpe)
rep_tab <- rbind(
  row("Capital gains", g, ga, g - infl),
  row("Gross yields", log(1 + s$GrossYield), s$GrossYield),
  row("Net yields", log(1 + s$NetYield), s$NetYield),
  row("Total returns", tot, tot_a, tot - infl, sharpe))

paper <- data.frame(Series = rep_tab$Series,
  GeoMean = c(2.6, 9.9, 5.4, 8.0), GeoSD = c(10.3, 2.0, 1.2, 10.3),
  AriMean = c(3.1, 10.5, 5.5, 8.7), AriSD = c(10.6, 2.3, 1.2, 10.6),
  RealMean = c(-0.6, NA, NA, 4.8), RealSD = c(10.3, NA, NA, 10.3),
  Sharpe = c(NA, NA, NA, 0.35))

cmp <- rep_tab; cmp[-1] <- round(cmp[-1], 2)
cat("\nReplication:\n"); print(cmp, row.names = FALSE)
cat("\nPaper:\n"); print(paper, row.names = FALSE)
cat(sprintf("Mean tax rate %.1f%% (SD %.1f); mean vacancy rate %.1f%%\n",
            100*mean(s$TaxRate), 100*sd(s$TaxRate), 100*mean(s$VacancyRate)))
write.csv(cmp, "output/table2_replication.csv", row.names = FALSE)

# LaTeX table: replication with paper values below
f <- function(x, d = 1, pct = TRUE) ifelse(is.na(x), "",
       paste0(formatC(x, format = "f", digits = d), if (pct) "\\%" else ""))
line <- function(r, label) paste(label, paste(c(f(unlist(r[2:7])),
          f(r$Sharpe, 2, FALSE)), collapse = " & "), sep = " & ")
tex <- c("\\resizebox{\\textwidth}{!}{%", "\\begin{tabular}{lccccccc}", "\\toprule",
  " & \\multicolumn{2}{c}{Geometric} & \\multicolumn{2}{c}{Arithmetic} & \\multicolumn{2}{c}{Real geom.} & \\\\",
  "Series & Mean & SD & Mean & SD & Mean & SD & Sharpe \\\\", "\\midrule")
for (i in 1:4) tex <- c(tex,
  paste(line(rep_tab[i, ], rep_tab$Series[i]), "\\\\"),
  paste(line(paper[i, ], "\\quad \\textit{Paper}"), "\\\\"))
tex <- c(tex, "\\bottomrule", "\\end{tabular}}")
writeLines(tex, "output/table2.tex")

# Figure 1: gross yields
pdf("output/figure1_gross_yields.pdf", width = 8, height = 4.5)
plot(s$Year, 100 * s$GrossYield, type = "l", lwd = 2, xlab = "", ylab = "Gross yield (%)",
     ylim = c(0, 100 * max(s$GrossYield) * 1.05))
grid()
invisible(dev.off())

# Figure 2: real cumulative total return and capital gain, 1900 = 100, log scale
# 1900 is the base year, so returns accumulate from 1901 on
cum <- function(r) 100 * exp(c(0, cumsum(r[-1])))
tr <- cum(tot - infl); cg <- cum(g - infl)
pdf("output/figure2_real_returns.pdf", width = 8, height = 4.5)
plot(s$Year, tr, type = "l", lwd = 2, log = "y", ylim = range(tr, cg),
     xlab = "", ylab = "1900 = 100 (log scale)")
lines(s$Year, cg, lwd = 2, lty = 2)
legend("topleft", c("Total return", "Capital gain"), lty = 1:2, lwd = 2, bty = "n")
grid()
invisible(dev.off())
