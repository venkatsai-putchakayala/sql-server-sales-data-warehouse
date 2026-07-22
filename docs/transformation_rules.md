# Silver transformation rules

This document explains the business and data-quality logic implemented by `silver.load_silver`.

## CRM customer data

| Rule | Reason |
|---|---|
| Remove records with a null customer ID | Customer ID is the integration key for the customer entity. |
| Keep the newest row per customer ID | The source contains duplicate versions; the latest create date is treated as current. |
| Trim first and last names | Source values contain leading and trailing spaces. |
| Map `S` to `Single` and `M` to `Married` | Makes coded values readable for analysts. |
| Map `F` to `Female` and `M` to `Male` | Standardizes gender values before CRM/ERP integration. |
| Map unknown values to `n/a` | Prevents inconsistent blanks and codes in reporting. |

## CRM product data

| Rule | Reason |
|---|---|
| Derive `cat_id` from the first five characters of `prd_key` | Links CRM products to the ERP category file. |
| Derive the business product key from the remaining characters | Removes the category prefix used only by the source system. |
| Replace null product costs with `0` | Provides a deterministic numeric value for reporting. |
| Expand product-line codes into descriptive names | Converts `M`, `R`, `S`, and `T` into readable categories. |
| Derive product end date using `LEAD()` | Creates effective date ranges for product versions. |

## CRM sales data

| Rule | Reason |
|---|---|
| Convert valid `YYYYMMDD` integers to SQL dates | Makes time-based analysis possible. |
| Replace malformed or zero date values with `NULL` | Avoids conversion errors and false dates. |
| Recalculate sales when the source amount is null, nonpositive, or inconsistent | Enforces `sales = quantity × absolute price`. |
| Recalculate unit price when the source price is null or nonpositive | Repairs invalid transaction values. |

## ERP customer data

| Rule | Reason |
|---|---|
| Remove the `NAS` prefix from ERP customer IDs | Aligns the ERP identifier with the CRM customer key. |
| Replace future birthdates with `NULL` | Future dates are unambiguously invalid. |
| Standardize gender variants | Consolidates `F`, `Female`, `M`, and `Male`. |

Very old but possible birthdates are retained because the source does not provide enough evidence to correct them safely.

## ERP location data

| Rule | Reason |
|---|---|
| Remove hyphens from customer IDs | Aligns the ERP location key with the CRM key. |
| Convert `DE` to `Germany` | Expands the country code. |
| Convert `US` and `USA` to `United States` | Consolidates equivalent source values. |
| Convert blank or null countries to `n/a` | Makes missing geography explicit. |

## ERP category data

Category, subcategory, and maintenance fields are trimmed before loading Silver. Their IDs remain unchanged so they can join to the derived CRM category ID.

## Gold integration rules

- CRM supplies the core customer record.
- ERP supplies country and birthdate.
- CRM gender is preferred unless it is `n/a`; ERP gender is the fallback.
- Only current products, identified by a null product end date, are exposed in `gold.dim_products`.
- Sales records are connected to dimensions through the source customer ID and product number.
