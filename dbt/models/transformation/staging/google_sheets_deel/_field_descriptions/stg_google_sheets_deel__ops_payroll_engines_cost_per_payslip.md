# stg_google_sheets_deel__ops_payroll_engines_cost_per_payslip

{% docs stg_google_sheets_deel__ops_payroll_engines_cost_per_payslip__payroll_engines_cost_per_payslip_id %}
Unique identifier for each payroll engines cost per payslip record, generated from country code, company name, and validity from date
{% enddocs %}

{% docs stg_google_sheets_deel__ops_payroll_engines_cost_per_payslip__country_code %}
ISO country code (e.g., GB for United Kingdom)
{% enddocs %}

{% docs stg_google_sheets_deel__ops_payroll_engines_cost_per_payslip__company_name %}
Name of the company (e.g., Deel, SafeGuard, PaySpace)
{% enddocs %}

{% docs stg_google_sheets_deel__ops_payroll_engines_cost_per_payslip__payroll_engine_cost_per_payslip %}
Cost per payslip for the payroll engine in this country and company, rounded to 2 decimal places
{% enddocs %}

{% docs stg_google_sheets_deel__ops_payroll_engines_cost_per_payslip__month_from %}
Start month when this cost becomes effective; defaults to 1900-01-01 if null
{% enddocs %}

{% docs stg_google_sheets_deel__ops_payroll_engines_cost_per_payslip__month_to %}
End month when this cost is no longer effective; defaults to 9999-12-31 if null
{% enddocs %}

{% docs stg_google_sheets_deel__ops_payroll_engines_cost_per_payslip__data_ingested_at %}
Timestamp indicating when this record was ingested from the source Google Sheet
{% enddocs %}
