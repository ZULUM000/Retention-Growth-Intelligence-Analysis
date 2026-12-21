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
| Marketing campaigns | Customer Personality Analysis (marketing_campaign.csv), downloaded from Maven Analytics or Kaggle | 2,240 customers documented, 27 columns; actual row count recorded on import | Public domain (Maven copy) | [Maven Analytics](https://mavenanalytics.io/data-playground/marketing-campaign-results), [data description](https://www.stat.cmu.edu/capstoneresearch/fall2021/315files_f21/team11.html) |

**Dataset choices.** The Bulgarian business-customer churn file ([Mendeley Data](https://data.mendeley.com/datasets/nrb55gr66h), 8,454 real records) is larger, but it has only account revenue and subscriber counts: no contract, tenure or service columns, so it cannot explain why customers leave. Telco is used for the core analysis. For staff attrition, the absenteeism dataset measures time off, not leaving, so IBM HR is the only dataset with a documented attrition flag and job, income and tenure fields.

Raw files are not committed to this repository. Download them from the links above and load them with the scripts in `sql/`.

## Limitations

- **Customer churn:** the Telco file is an IBM sample of consumer customers, not a live operator's data, and it records churn within the last month only, so there is no churn trend over time.
- **Staff attrition:** the IBM HR data is fictional, small (1,470 rows) and has no leave dates, so attrition is a snapshot rate. I found no large, free, real attrition dataset. Findings show association with leaving, not cause, and any group under 30 people is reported with its count and not treated as a finding.
- **Sales performance:** row counts and column lists for the CRM dataset are confirmed after import. Open deals are excluded from win-rate calculations.
- **Marketing campaigns:** the Maven copy of this dataset lists 499 records, while its description and the original file say 2,240 customers. The row count is checked on download and the README is updated with whichever file is used. Any campaign profit figure states its cost and revenue assumptions.
- **General:** all data is public, historical and not from one company, so findings describe the datasets, not any real business.

## Repository layout (planned)

```
sql/        numbered scripts, run in order from a clean database
images/     dashboard screenshots
findings/   findings summary per module
README.md
```

## Tools

PostgreSQL · Power BI · DAX
