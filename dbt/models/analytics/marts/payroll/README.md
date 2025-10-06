# Payroll Schema

## Overview
This README provides an overview of the payroll data pipeline, helping the data team understand its purpose, structure, and the key models across the intermediate and analytics layers.
The pipeline integrates data from multiple sources, including Deel’s PostgreSQL data warehouse and Google Sheets, and standardizes it into a consistent schema. These models focus on payroll cycles across different contract types — EOR, GP, USP, and PEO — ensuring that the data is clean, reliable, and ready for downstream reporting and analysis.

<details>
  <summary><strong>Payslip Pipeline</strong></summary>

The payslip pipeline starts with raw payslip data in `deel.public.payslips` and applies a sequence of transformations. These transformations gradually clean, enrich, and standardize the data until it becomes a **fact table** ready for reporting and analysis.

**Table with model in payslip pipeline and key information:**

| Data Layer      | Model Name                       | Description                                                                                                                                                 | Hard-deleted Records | Soft-deleted Records | Deel Internal Records | Enhanced Data Quality | Business Logic |
|-----------------|----------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------------|----------------------|-----------------------|-----------------------|----------------|
| **Source**      | `raw.deel_public.payslips`       | It has the full set of payslip records                                                                                                                      | ✅                   | ✅                    | ✅                    | ❌                     | ❌              |
| **Staging**     | `stg_deel_public__payslips`      | Removes hard-deleted records and applies only light transformations.                                                                                        | ❌                   | ✅                    | ✅                    | ❌                     | ❌              |
| **Intermediate**| `int_payslip_enriched`           | Enhances data with business logic (joins with related models, creates unified `contract_id`, etc). ⚠ Still includes payslips for Deel’s internal contracts. | ❌                   | ✅                    | ✅                    | ✅                     | ✅              |
| **Intermediate**| `int_payslip_excl_deelers`       | Excludes payslips related to Deel’s internal contracts. ⚠ Payslips with `null contract_id` are **not** removed.                                             | ❌                   | ✅                    | ❌                    | ✅                     | ✅              |
| **Fact**        | `fact_payslips`                  | Final analytics table, cleansed and standardized, ready for reporting and analysis. ⚠ Payslips with `null contract_id` may remain.                          | ❌                   | ❌                    | ❌                    | ✅                     | ✅              |


**Mermaid Diagram for Payslip Pipeline**
```mermaid
flowchart LR
    A[Source: raw.deel_public.payslips] --> B[Staging: stg_deel_public__payslips]
    B --> C1[Intermediate: int_payslip_enriched]
    C1 --> C2[Intermediate: int_payslip_excl_deelers]
    C2 --> D[Mart: 
    fact_payslips
    ]
```

**FAQ**

**Q1: Which model should I use for reporting?**  
Depends of the use case. Check the table above to identify the best model to use downstream.

**Q2: Why do some models still contain Deel internal contracts?**  
The intermediate model **`int_payslip_enriched`** retains internal contracts for completeness and specific use cases.  
For analytics and reporting that don't need this records, use **`int_payslip_excl_deelers`** or **`fact_payslips`**.  

**Q3: Why do we keep soft-deleted records?**  
Some report models uses the soft-deleted records for some metrics.

**Q4: Why do we keep payslip records without contract_id?**
Payslips without a contract ID are valid records. Sometimes, the operations team uploads payslip packages containing payslip files (1 payslip file = 1 record in payslip models) not linked to any employee in Gross-to-Net (G2N) reports. 
These files lack a contract ID and are therefore rejected or escalated for investigation.