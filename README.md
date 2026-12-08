# Replication: Eichholtz, Korevaar, Lindenthal and Tallec (2021), Amsterdam

Replicates the Amsterdam rows of Table 2 (1900-1979) and the Amsterdam parts of
Figures 1 and 2 of "The Total Return and Risk to Residential Real Estate",
*Review of Financial Studies* 34(8), 3608-3646, doi:10.1093/rfs/hhab042.

## Run
From the repository root: `Rscript main.R` (R 4.3.3, base R only).

## Structure
| File | Content | Output |
|---|---|---|
| `code/01_price_index.R` | repeat-sales price index (OLS) | `price_index.csv` |
| `code/02_yields.R` | gross yields, tax rates, net yields | `yields.csv` |
| `code/03_table_figures.R` | Table 2 and figures | `table2.tex`, `table2_replication.csv`, `figure1_gross_yields.pdf`, `figure2_real_returns.pdf` |
| `code/04_checks.R` | reconciliation and sensitivity checks | `checks.csv` |

All outputs are written to `output/`.

## Data
Source: the authors' replication repository,
https://github.com/thies/total-return-to-real-estate (commit 2d083e3, accessed 30.11.2026).

- `DataAmsRepeatSales.csv`, `DataAmsterdamInput.csv`, `AmsRPI.csv`: unmodified copies.
- `AmsMacro.csv`: columns Year, CPI, VacancyRate, TaxIndex, JordaBondYield
  extracted from the authors' `TimeSeriesAmsAnalysis.csv`. These series are taken
  as given and are not reconstructed here.

The rent price index used for the outlier filter, the 30% cost fraction and the
13% tax level used for the years before 1923 are also taken from the authors.

## Website
Live at https://rental-dividend.github.io/

`index.html` is a self-contained interactive page about the paper for a general
audience (no server, no external libraries). `code/05_web_data.R`, run as part of
`main.R`, writes the replication results into the block between the `DATA_START`
and `DATA_END` markers. Values quoted from the published paper (Tables 2 and 3 and
the text) are typed directly into the page. The fonts (Bricolage Grotesque and
Source Sans 3, SIL Open Font License) are embedded in the file.

To publish with GitHub Pages: Settings, Pages, Deploy from a branch, `main`, `/ (root)`.
