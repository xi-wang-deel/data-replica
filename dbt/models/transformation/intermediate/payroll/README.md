# Payroll Data Guideline

## Intro
This README provides guidance for the data team to understand the **payroll data pipeline** and its models within the intermediate layer.

---

<details>
  <summary><strong>Payslip Pipeline</strong></summary>

The payslip pipeline starts with raw payslip data in `deel.public.payslips` and applies a sequence of transformations. These transformations gradually clean, enrich, and standardize the data until it becomes a **fact table** ready for reporting and analysis.

---

### 1. Source
- **`raw.deel_public.payslips`**  
The raw table contains the full set of payslip records, including hard-deleted and soft-deleted entries, as well as records for Deel’s internal contracts.

**Characteristics:**
- Hard-deleted records:     ✅  
- Soft-deleted records:     ✅  
- Deel internal contracts:  ✅  
- Data quality issues:      ✅  
- Business logic applied:   ❌  

---

### 2. Staging Model
- **`stg_deel_public__payslips`**  
This staging model removes **hard-deleted records** and applies only light transformations. The purpose is to keep the data as close as possible to the source while ensuring consistency.

**Characteristics:**
- Hard-deleted records:     ❌  
- Soft-deleted records:     ✅  
- Deel internal contracts:  ✅  
- Data quality issues:      ✅  
- Business logic applied:   ❌  

---

### 3. Intermediate Models

- **`int_payslip_enriched`**  
This model enhances the payslip data by:  
  - Adding business logic through joins with related models;  
  - Fixing data quality issues (e.g., payroll event ID data completeness);  
  - Creating a unified `contract_id` via coalesce of different contract ID dimensions for each payroll contract type.  

⚠️ **Note:** This model still includes payslips for Deel’s internal contracts. It should not be used downstream, except in use cases that explicitly require access to those records or to the full dataset of payslips.

**Characteristics:**
- Hard-deleted records:     ❌  
- Soft-deleted records:     ✅  
- Deel internal contracts:  ✅  
- Data quality issues:      ❌  
- Business logic applied:   ✅  

---

- **`int_payslip_excl_deelers`**  
This model builds on `int_payslip_enriched` but excludes payslips related to Deel’s internal contracts.  
⚠️ Payslips **without a contract ID** are not removed here.

**Characteristics:**
- Hard-deleted records:     ❌  
- Soft-deleted records:     ✅  
- Deel internal contracts:  ❌  
- Data quality issues:      ❌  
- Business logic applied:   ✅  

---

![Payslip Pipeline Diagram](/Users/joaopedroducatti/Desktop/Screenshot 2025-08-29 at 3.31.56 PM.png)