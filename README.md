# Retention & Growth Intelligence Analysis

SQL + Power BI analysis of customer churn, staff attrition, sales performance and marketing campaigns, turning four business problems into decisions on who leaves, what sells, and where the budget works.

> **Status:** in progress. Module 1 (customer churn) is complete in SQL and Power BI. The other modules are added one at a time as they are finished.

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
| Customer churn | Telco Customer Churn (IBM sample, Cognos version with churn reasons) | 7,043 customers, 33 columns | CC BY 4.0 | [Mendeley Data](https://data.mendeley.com/datasets/phsxg9ssrf) |
| Staff attrition | IBM HR Analytics Attrition | 1,470 rows, 35 columns | Not stated | [OpenML](https://k8sapi.openml.org/d/43696) |
| Sales performance | CRM Sales Opportunities (four tables) | Confirm after import | Public domain | [Maven Analytics](https://mavenanalytics.io/data-playground/crm-sales-opportunities) |
| Marketing campaigns | Customer Personality Analysis (marketing_campaign.csv), downloaded from Maven Analytics | 2,240 customers documented, 27 columns; actual row count recorded on import | Public domain (Maven copy) | [Maven Analytics](https://mavenanalytics.io/data-playground/marketing-campaign-results), [data description](https://www.stat.cmu.edu/capstoneresearch/fall2021/315files_f21/team11.html) |

**Dataset choices.** The Bulgarian business-customer churn file ([Mendeley Data](https://data.mendeley.com/datasets/nrb55gr66h), 8,454 real records) is larger, but it has only account revenue and subscriber counts: no contract, tenure or service columns, so it cannot explain why customers leave. Telco is used for the core analysis. For staff attrition, the absenteeism dataset measures time off, not leaving, so IBM HR is the only dataset with a documented attrition flag and job, income and tenure fields.

Raw files are not committed to this repository. Download them from the links above and load them with the scripts in `sql/`.

## Limitations

- **Customer churn:** the data is IBM's sample for a fictional telecom company, not a real operator's records, so findings describe this dataset only. It is a snapshot: churn means the customer left in the last month, so there is no trend over time. Eleven customers with 0 months of tenure have no total charges, which are left blank and not set to zero. Churn reasons exist only for customers who left, and "Don't know" is 8.24% of them. The band edges (tenure, monthly charge) and the risk score rules are my own choices, and the score was built from the same data it describes. IBM's own churn score is left out because it is a model output, and its lifetime-value estimate (`cltv`) is kept in the data but not used in the findings. Everything here shows association, not cause.
- **Staff attrition:** the IBM HR data is fictional, small (1,470 rows) and has no leave dates, so attrition is a snapshot rate. I found no large, free, real attrition dataset. Findings show association with leaving, not cause, and any group under 30 people is reported with its count and not treated as a finding.
- **Sales performance:** row counts and column lists for the CRM dataset are confirmed after import. Open deals are excluded from win-rate calculations.
- **Marketing campaigns:** the Maven Analytics copy is used. Its page lists 499 records but describes 2,240 customers, so the actual row count will be recorded here when Module 4 is loaded. Any campaign profit figure states its cost and revenue assumptions.
- **General:** all data is public, historical and not from one company, so findings describe the datasets, not any real business.

## How to read the numbers

The dashboard shows each group in two ways, and they are two views of the same 26.54%.

- **Churn rate** is the share of a group that left. "43% of month-to-month customers left" means 43 out of every 100 customers on that contract left. It tells you how risky a group is.
- **Contribution to churn** is the group's slice of the overall 26.54%. It is the group's churn rate multiplied by the group's share of all customers. For month-to-month: 42.71% x 55.02% of customers = 23.50 points. Add up the contributions of all groups in a chart and you get the overall 26.54%. It tells you where the customers who left come from.

| Contract | Customers | Left | Churn rate | Contribution |
|---|---|---|---|---|
| Month-to-month | 3,875 | 1,655 | 42.71% | 23.50 |
| One year | 1,473 | 166 | 11.27% | 2.36 |
| Two year | 1,695 | 48 | 2.83% | 0.68 |
| **All customers** | **7,043** | **1,869** | **26.54%** | **26.54** |

The dashboard charts show the contribution. The churn rate appears in each chart's tooltip.

## Findings

### Module 1: Customer churn, in plain terms

![Customer churn page of the Power BI dashboard](images/customer-churn.png)

**The big picture.** About 1 in 4 customers left (1,869 of 7,043, or 26.54%). The customers who left paid more than the average customer: they were 26.54% of customers but 30.50% of monthly revenue (139,130.85 of 456,116.60).

**What we found:**

1. **Contract type is the strongest sign.** On a rolling month-to-month contract, 43 out of every 100 customers left. On a one-year contract it was 11 out of 100, and on a two-year contract only 3 out of 100. Month-to-month customers are over half of the customer base but make up almost 89% of everyone who left.
2. **The first year is the danger zone.** Almost half (47%) of customers in their first 12 months left. After four years or more, about 1 in 10 left. People who left had stayed 18 months on average, against 37.6 months for people who stayed.
3. **Fiber optic customers leave far more than DSL customers.** 42 out of 100 fiber customers left, against 19 out of 100 DSL customers. Customers with no internet at all rarely left (7 out of 100).
4. **Customers with extra protection services tend to stay.** With none of the four add-ons (online security, online backup, device protection, tech support), 57 out of 100 left. With all four, only 5 out of 100 did. Online security and tech support show the biggest difference.
5. **How people pay matters.** 45 out of 100 customers paying by electronic check left, against 15 to 19 out of 100 for the other three methods (mailed check, bank transfer, credit card).
6. **Price alone does not explain it.** Churn rises with the monthly bill up to the 70-89.99 band, then falls slightly in the highest band. Fiber customers dominate the higher bands, so price and product are tangled together.
7. **People say they left for competitors and poor service, not price.** At least a third of leavers named a competitor (better speeds, more data, a better offer or better devices). At least 17.5% blamed staff attitude. "Price too high" was given by only 5.24%. (These shares come from the ten most common reasons, so they are minimums.)
8. **A simple risk score separates the groups clearly.** Customers earn one point for each warning sign: month-to-month contract, first year, fiber optic, electronic check, and no online security or tech support. Customers with 0 to 1 warning signs: 5 out of 100 left. Customers with 4 to 5 warning signs: 64 out of 100 left.

| Risk tier | Customers | Churn rate | Share of all who left | Monthly revenue lost |
|---|---|---|---|---|
| Low (0-1 warning signs) | 2,998 | 5.30% | 8.51% | 11,125.95 |
| Medium (2-3) | 2,557 | 29.57% | 40.45% | 51,990.80 |
| High (4-5) | 1,488 | 64.11% | 51.04% | 76,014.10 |

The High tier is 21% of customers but holds half of everyone who left and 54.6% of the lost revenue.

**What the business could do with this** (suggestions from the data, not tested):
- Offer a discount or perk to move month-to-month customers onto a one- or two-year contract.
- Put extra effort into the first year, such as a check-in after the first few months.
- Look into why fiber customers leave, starting with speed and reliability, since competitors' speeds were a common reason.
- Bundle online security and tech support into packages, or offer them free for a trial period.
- Encourage customers to move from electronic check to automatic payment.

**Revenue scenario (an assumption, not a forecast).** If retention work saved 10%, 20% or 30% of the High-tier customers who would otherwise leave, and each saved customer kept paying the same monthly charge, the business would keep 7,601.41, 15,202.82 or 22,804.23 a month (91,216.92, 182,433.84 or 273,650.76 over 12 months).

**Limits.** These are patterns in one snapshot, not proof of cause. Contract, billing and payment method overlap, so customers who take protection services may simply be more settled customers. The risk score rules were chosen from this same data, so its rates describe this dataset and do not measure how well it would predict new customers.

The dashboard page for this module will be added as `images/customer-churn.png`.

## Data dictionary

### Module 1: Customer churn

The Power BI page reads one customer-level table, `churn.vw_churn_scored`, with one row per customer.

| Column | What it means |
|---|---|
| `customer_id` | Unique code for the customer. |
| `state`, `city` | Where the customer lives. |
| `gender` | Male or Female, as recorded. |
| `is_senior` | Yes if the customer is a senior citizen. |
| `partner`, `dependents` | Yes if the customer has a partner or people who depend on them. |
| `tenure_months` | How many months the customer has been with the company. |
| `tenure_band` | Tenure grouped into four bands: 0-12, 13-24, 25-48 and 49-72 months. |
| `phone_service`, `multiple_lines` | Whether the customer has phone service and more than one line. |
| `internet_service` | Type of internet: DSL, Fiber optic, or No (no internet). |
| `online_security`, `online_backup`, `device_protection`, `tech_support` | Whether the customer pays for each protection add-on. "No internet service" means they have no internet, so cannot have it. |
| `streaming_tv`, `streaming_movies` | Whether the customer pays for streaming add-ons. |
| `protection_services` | How many of the four protection add-ons the customer has (0 to 4). |
| `contract` | Month-to-month (rolling, can leave any month), One year or Two year. |
| `paperless_billing` | Yes if the customer gets bills by email and not on paper. |
| `payment_method` | Electronic check, Mailed check, Bank transfer (automatic) or Credit card (automatic). |
| `monthly_charges` | What the customer pays each month. |
| `total_charges` | Everything the customer has paid so far. Blank for brand-new customers (0 months), stored as empty. |
| `charge_band` | Monthly charges grouped into four price ranges: under 35, 35-69.99, 70-89.99 and 90 and above. |
| `churned` | 1 if the customer left in the last month, 0 if they stayed. |
| `churn_reason` | The reason a leaving customer gave. Empty for customers who stayed. |
| `cltv` | IBM's estimate of how much the customer is worth over their lifetime. |
| `risk_score` | Warning signs, 0 to 5: month-to-month contract, 12 months or less with the company, fiber optic, pays by electronic check, internet customer with no online security and no tech support. |
| `risk_tier` | Low (0-1), Medium (2-3) or High (4-5), from the risk score. |

The Power BI measures:

| Measure | What it means |
|---|---|
| Customers | Number of customers in the current selection. |
| Churned Customers | How many of them left. |
| Churn Rate | Churned customers divided by customers: the share of the group that left. |
| Contribution to Churn | Churned customers divided by all 7,043 customers: how much of the overall 26.54% the group accounts for. |
| Monthly Revenue Lost | Monthly charges of the customers who left. |
| Avg Tenure Churned | Average months with the company, for customers who left. |
| Reason Share | A reason's share of all customers who left. |

`churn_score` from the original file is left out on purpose: IBM calculated it with a prediction model, so using it to explain churn would be circular.

Dictionaries for the other three modules are added when each one is loaded, so that they describe the real columns.

## Repository layout (planned)

```
sql/        numbered scripts, run in order from a clean database
images/     dashboard screenshots
findings/   findings summary per module
README.md
```

## Tools

PostgreSQL · Power BI · DAX
