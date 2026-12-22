# Retail Electricity Reporting & Reconciliation: Case Study

An Excel and Power Query project covering month-end accruals, Scope 2 emissions and store benchmarking. It shows how I'd approach a month-end electricity close: building the accrual, validating the numbers, and flagging discrepancies and stores worth investigating. The workbook closes October 2026 for about 400 fictional stores across two fictional brands. All data is synthetic, generated with a seeded Python script. This is a case study, not a production system.

**Business Question:** How can finance close store electricity costs each month with an accrual it can trust, report Scope 2 emissions from the same data, and see which stores need attention?

**Key Finding:** Two unsubstantiated consumption readings were rejected at the reporting cutoff, reducing the accrual by $11,398.66. Across matched invoices, the net variance was $2,466.77, approximately 2% of the corresponding accrual.

## Key results

| Area | Result |
|---|---|
| Accrual journal | $120,417.69 over 314 lines (157 stores); debits equal credits |
| By brand | Brand A $88,146.24, Brand B $32,271.45 |
| Accrual method | 114 stores on actual readings, 40 on estimates, 3 on reviewer overrides; 31.9% of the value from estimates and overrides |
| Scope 2 emissions | 845.2 tCO2-e, location-based (740.9 from actual kWh, 95.0 estimated, 9.3 override) |
| Reconciliation | Net variance on 142 invoiced stores $2,466.77; 10 stores over both materiality thresholds; 14 stores with no invoice yet |
| Benchmarking | 351 stores compared with similar stores; 56 flagged for investigation, 5 of them Priority |
| Rejected readings | $11,398.66 not booked by rejecting the two spike readings |
| Data issues | 22 found (14 blocking, 8 for review); all 22 resolved before release |
| Release status | Finance journal and Scope 2 report both ready for release |

## Files in this folder

| File | What it is |
|---|---|
| `Vivek_Dhanwada_Retail_Electricity_Reporting.xlsx` | The workbook. Open the 00 Read Me tab first. |
| `data/stores.csv` | Store master: brand, state, floor area, cost centre, open and close dates |
| `data/consumption_2026-09.csv` to `consumption_2026-11.csv` | Monthly meter readings, with the date each reading became available |
| `data/invoices_2026-10.csv`, `invoices_2026-11.csv` | Supplier invoices and credit notes, with received dates |
| `data/reference_tariffs_illustrative.csv` | One illustrative rate per state |
| `data_refresh_test/` | December files used to test the monthly refresh (not part of the October close) |
| `power_query/` | The M code for the two queries (also inside the workbook) |

## How the workbook flows

1. **Load:** Power Query reads every consumption and invoice file in the data folder and stacks them into one table each (tabs 03a and 03b). Tab 03 checks the invoices for duplicates, conflicts and other problems.
2. **Calculate:** Tab 04 holds one row per store per month. For the reporting month it decides whether each store is accrued, which method sets its kWh, and its cost.
3. **Post:** Tab 05 builds the journal: one debit to electricity expense and one credit to accrued expenses per store. Once approved, the lines are frozen on tab 12, and tab 06 reverses them on the first day of the next month.
4. **Check:** Tab 07 reconciles each accrual against the invoice that arrived after the cutoff. Tab 08 calculates Scope 2 emissions. Tab 09 benchmarks usage against similar stores.
5. **Release:** Tab 10 lists every data issue, the treatment applied and whether the problem actually cleared, then sets a separate release status for the finance journal and the Scope 2 report. Tab 11 is the one-page summary.

| Tab | Purpose |
|---|---|
| 00 Read Me | Overview, results, method and refresh steps |
| 01 Store Master | Store reference data, never edited |
| 02 Reference Data | Reporting month, cutoff, thresholds, tariffs, emission factors, GL accounts |
| 03 Electricity Data | Readings and invoices with invoice checks |
| 03a / 03b (query) | Power Query output |
| 04 Accrual Calculation | The engine; helper columns collapsed |
| 05 Journal Upload | Accrual journal |
| 06 Reversal Journal | Reversal built only from the approved copy |
| 07 Accrual Reconciliation | Accrual against invoices received later |
| 08 Scope 2 | Emissions by store, state and brand |
| 09 Benchmarking | kWh per sqm against similar stores |
| 10 Validation | Checks, issue register, overrides, corrections, release status |
| 11 Summary | One-page view for a manager |
| 12 Approved Snapshot | Frozen approved journal and approval log |

## Method

- **Cutoff:** the October books close on what is known by 5 November 2026. Readings and invoices that arrive later never change the October accrual.
- **What is accrued:** an active store whose October invoice arrived by the cutoff goes through accounts payable. Every other active store is accrued unless a data issue prevents it; those stores are listed on tab 10 and the journal cannot be released until they are resolved.
- **How kWh is set,** in order of preference:
  1. The actual meter reading, or the kWh on an invoice received by the cutoff
  2. Last month's kWh scaled by the number of days
  3. The median kWh per sqm of at least 5 similar stores (same brand, state and size band) times the store's floor area
  4. A reviewer override with a written reason

  Stores with conflicting data are set aside and use a reviewer override. The method is recorded on every store.
- **Cost:** kWh x the state's illustrative tariff, ex GST, rounded to cents per store.
- **Reconciliation:** a variance is material when it is over both $100 and 10% of the accrual. Both thresholds are parameters.
- **Scope 2:** kWh x the state's location-based factor from the National Greenhouse Accounts Factors 2026 (Table 1), divided by 1,000 to give tonnes.
- **Benchmarking:** only stores with an actual reading, a floor area and a valid state are compared, so an estimate cannot create a flag. A store 25% or more above the median of similar stores is flagged for investigation; if it is also up 15% or more on last month it is Priority. Where a state group has fewer than 5 stores, the same brand and size band across all states is used.

## Data issues and release controls

The source data contains planted errors, which stay unchanged in the source tabs and CSVs. The workbook detects them on tab 10:

| Type | Examples | Count |
|---|---|---|
| Blocking | Store listed twice in the master, missing cost centre, invalid state code, no estimate possible, conflicting readings, duplicate or conflicting invoices, invoice for a store not in the master | 14 |
| Review | Consumption spikes, negative reading, missing floor area, invoice rate outside tariff tolerance, billing after store closure | 8 |

Each issue is treated through a correction, a reviewer override, an exclusion or a rule, with who, when and why recorded. Two controls matter most:

- **A log entry alone does not clear an issue.** A blocking issue counts as resolved only when its treatment has actually fixed the problem in the data. Deleting a correction while leaving its log entry puts the issue back to "Logged, problem not cleared" and blocks release.
- **Each output has its own release status.** The finance journal and the Scope 2 report are each blocked only by the issues that affect them.

The two spike readings (ST-0028 and ST-0061, about 10 times the prior month) could not be substantiated at the cutoff, so the review rejected them and both stores were estimated from the prior month. Invoices received after the cutoff were not used for that decision. Accepting the readings would have added $11,398.66 to the accrual.

## Power Query and monthly refresh

The workbook already contains the two queries, so it opens and reads correctly without any setup. To run a refresh on your own machine:

1. Put the CSVs in a folder and enter its path in DataFolder on tab 02.
2. Set Data > Get Data > Query Options > Privacy (current workbook) to ignore privacy levels, because the query reads its path from a cell.
3. Run Data > Refresh All.

Each month after that:

1. Add the new month's consumption and invoice files to the data folder and run Refresh All.
2. Set the reporting month and the cutoff date on tab 02. Posting and reversal dates follow automatically.
3. Update the store master by hand for new or closed stores.
4. Review the new month's issues, then approve: paste the journal into tab 12 and add a row to the approval log.

Capacity is 3,500 rows per data table and store-month rows through March 2027. A check blocks release if the data no longer fits, rather than cutting it off.

**Refresh test:** with the December files added, the queries loaded 1,583 consumption and 1,186 invoice rows. Switching the reporting month to November produced a draft November journal of $104,671.23 over 236 lines, while the approved October reversal stayed unchanged. October was then restored.

## Testing

- **Excel:** the workbook was tested in Excel 2021 for Windows (Version 2611): every headline figure checked against expected values, the Power Query setup and refresh test run, then saved and reopened.
- **Independent recalculation:** every headline figure (journal, brand split, method counts, reconciliation, Scope 2, benchmarking, spike sensitivity, issue counts) was checked against a separate recalculation from the source CSVs.
- **Control tests:** corrections, exclusions and overrides were removed or invalidated one at a time to confirm the blocking issue reopened and the relevant release status changed. Logging an issue alone does not clear it.
- **Approval tests:** a data change after approval does not change the approved journal or its reversal.

## Practices applied

1. Substantiate unusual readings before approval, so an unsupported number never reaches the journal.
2. Build reversals only from the approved journal, so later data changes cannot alter what was posted.
3. Compare stores within peer groups before acting on a flag; a flag is a prompt to investigate, not proof of waste.

## Scope and limits

- Synthetic data on fictional stores, brands, cost centres and accounts. Results say nothing about any real company, and the workbook is not based on any company's internal processes.
- Approval and every treatment of a data issue are simulated for this case study.
- Tariffs are one illustrative rate per state. Real bills also carry supply charges, peak and off-peak rates, demand and network charges, and billing periods that do not match calendar months; these would change the amounts, not the month-end steps.
- Emission factors are annual state averages, not monthly or site-specific. Three months of data only, with no weather adjustment, and benchmarking has no trading hours or fit-out data.
- Stores still without an invoice at the next month-end would be re-accrued at that close; re-accrual is not modelled.
- A case study, not a production system. Refresh is bounded to March 2027 and 3,500 rows per table.

## How it was built

I built this workbook with AI assistance. I set the reporting requirements and made the design decisions (estimation order, cutoff, materiality, release controls), reviewed and fixed the formulas, tested the workbook in desktop Excel and traced the key calculations store by store. Every headline figure was also checked against an independent recalculation from the source files.

**Tools:** Excel 2021, Power Query (M), structured table formulas, Python (data generation)
