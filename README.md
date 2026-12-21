# Retention & Growth Intelligence Analysis

SQL + Power BI analysis of customer churn, staff attrition, sales performance and marketing campaigns, turning four business problems into decisions on who leaves, what sells, and where the budget works.

> **Status:** in progress. Analysis starts 21 Dec 2026. Findings, screenshots and the dashboard will be added module by module.

## What this project answers

A consolidated analytics project that answers four questions a business asks every year: who is leaving, why people quit, what drives sales, and which campaigns pay back.

| Module | Question | Primary dataset |
|---|---|---|
| Customer churn | Which customers leave, and what do they have in common? | Telco Customer Churn (IBM sample) |
| Staff attrition | Which employees leave, and which working conditions go with it? | IBM HR Analytics Attrition |
| Sales performance | Which products, agents and deal stages win revenue? | CRM Sales Opportunities |
| Marketing campaigns | Which customers respond to offers, and which segments are worth targeting? | Customer Personality Analysis (marketing_campaign.csv) |

## Approach

The raw data is loaded into PostgreSQL untouched, cleaned through views, and explored with SQL (aggregates, window functions, segmentation). Each question gets its own insight view, and Power BI turns those views into a five-page dashboard: an executive summary plus one page per module. The analysis is rule-based SQL; no machine learning.

## Data sources

| Module | Dataset | Size | Licence | Link |
|---|---|---|---|---|
| Customer churn | Telco Customer Churn (IBM sample) | 7,043 customers, 21 columns | CC BY 4.0 | [Mendeley Data](https://data.mendeley.com/datasets/phsxg9ssrf) |
| Staff attrition | IBM HR Analytics Attrition | 1,470 rows, 35 columns | Not stated | [OpenML](https://k8sapi.openml.org/d/43696) |
| Sales performance | CRM Sales Opportunities (four tables) | Confirm after import | Public domain | [Maven Analytics](https://mavenanalytics.io/data-playground/crm-sales-opportunities) |
| Marketing campaigns | Customer Personality Analysis (marketing_campaign.csv), downloaded from Maven Analytics | 2,240 customers documented, 27 columns; actual row count recorded on import | Public domain (Maven copy) | [Maven Analytics](https://mavenanalytics.io/data-playground/marketing-campaign-results), [data description](https://www.stat.cmu.edu/capstoneresearch/fall2021/315files_f21/team11.html) |

**Dataset choices.** The Bulgarian business-customer churn file ([Mendeley Data](https://data.mendeley.com/datasets/nrb55gr66h), 8,454 real records) is larger, but it has only account revenue and subscriber counts: no contract, tenure or service columns, so it cannot explain why customers leave. Telco is used for the core analysis. For staff attrition, the absenteeism dataset measures time off, not leaving, so IBM HR is the only dataset with a documented attrition flag and job, income and tenure fields.

Raw files are not committed to this repository. Download them from the links above and load them with the scripts in `sql/`.

## Limitations

- **Customer churn:** the Telco file is an IBM sample of consumer customers, not a live operator's data, and it records churn within the last month only, so there is no churn trend over time.
- **Staff attrition:** the IBM HR data is fictional, small (1,470 rows) and has no leave dates, so attrition is a snapshot rate. I found no large, free, real attrition dataset. Findings show association with leaving, not cause, and any group under 30 people is reported with its count and not treated as a finding.
- **Sales performance:** row counts and column lists for the CRM dataset are confirmed after import. Open deals are excluded from win-rate calculations.
- **Marketing campaigns:** the Maven copy of this dataset lists 499 records, while its description and the original file say 2,240 customers. The row count is checked on download and the README is updated with whichever file is used. Any campaign profit figure states its cost and revenue assumptions.
- **General:** all data is public, historical and not from one company, so findings describe the datasets, not any real business.

## Findings

### Module 1: Customer churn

Baseline: 1,869 of 7,043 customers churned (26.54%). Churners paid 139,130.85 of the 456,116.60 monthly revenue (30.50%), so the customers who leave are worth more than average.

| Question | Finding |
|---|---|
| Does contract type matter? | Month-to-month customers churn at 42.71%, one-year at 11.27% and two-year at 2.83%. Month-to-month customers are 88.55% of all churners. |
| When do customers leave? | 47.44% churn in the first 12 months, falling to 9.51% after four years. The first year holds 55.48% of all churners. Churners left after 18.0 months on average, against 37.6 for those who stayed. |
| Which services go with staying? | Fiber optic churns at 41.89% against 18.96% for DSL. Churn falls from 56.67% with no protection add-ons to 5.32% with all four. Online security (14.61% against 41.77%) and tech support (15.17% against 41.64%) show the biggest gaps. Streaming add-ons show little difference. |
| Does payment method matter? | Electronic check churns at 45.29%, against 15% to 19% for the other three methods. Paperless billing is 33.57% against 16.33%. |
| Do higher charges churn more? | Not in a straight line: 10.86% under 35, 23.65%, 37.95%, then 32.86% at 90 and above. Fiber customers sit in the top bands, so price and product overlap. |
| Why do churners say they left? | The four competitor reasons together cover at least 33.2% of churners, and the two attitude reasons at least 17.5%. "Price too high" is 5.24%. (Based on the top 10 reasons only.) |

These are associations in one snapshot, not proof of cause. Payment method, billing and contract overlap.

**Risk tiers.** A simple rule-based score gives one point each for a month-to-month contract, tenure of 12 months or less, fiber optic, electronic check, and an internet customer with neither online security nor tech support.

| Tier | Customers | Churn rate | Share of all churners | Monthly revenue lost |
|---|---|---|---|---|
| Low (score 0-1) | 2,998 | 5.30% | 8.51% | 11,125.95 |
| Medium (2-3) | 2,557 | 29.57% | 40.45% | 51,990.80 |
| High (4-5) | 1,488 | 64.11% | 51.04% | 76,014.10 |

The High tier is 21% of customers but holds about half of all churners and 54.6% of the revenue lost. The rules were chosen from the same data, so these rates describe this dataset and do not measure how well the score would predict new customers.

**Revenue scenario (an assumption, not a forecast).** If retention work cut High-tier churners by 10%, 20% or 30%, and each saved customer kept paying the same monthly charge, the business would keep 7,601.41, 15,202.82 or 22,804.23 a month (91,216.92, 182,433.84 or 273,650.76 over 12 months).

The Power BI page for this module will be added to the repository as `images/customer-churn.png`.

## Repository layout (planned)

```
sql/        numbered scripts, run in order from a clean database
images/     dashboard screenshots
findings/   findings summary per module
README.md
```

## Tools

PostgreSQL · Power BI · DAX
