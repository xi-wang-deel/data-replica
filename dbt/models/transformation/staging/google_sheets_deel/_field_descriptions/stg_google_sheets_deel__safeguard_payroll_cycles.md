# stg_google_sheets_deel__safeguard_payroll_cycles

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__unique_key %}
Unique key for the table
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__legal_entity_id %}
The payroll's unique Salesforce Payroll ID (field in Cerebro)
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__legal_entity_name %}
The Payroll (field in Cerebro) name
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__legal_entity_country_code %}
2 digit country code from an inbuilt DOMO dataset
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__organization_id %}
The customer's unique Salesforce Account ID (field in cerebro)
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__organization_name %}
The Customer (field in Cerebro) unique name in Cerebro
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__payroll_cycle_id %}
Concatenation of Frequency (field in Cerebro)  and Period (field in Cerebro) columns
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__payroll_cycle_status %}
Current status of the payroll cycle
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__payroll_cycle_start_date %}
Payroll cycle start date is based on calendar dates as per 
-the Period (field in Cerebro) held in cerebro for all frequencies. 
-the Payroll Month (field in cerebro) and Payroll Year (field in Cerebro) held in cerebro for adhoc runs
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__payroll_cycle_end_date %}
Payroll cycle end date is based on calendar dates as per 
-the Period (field in Cerebro) held in cerebro for all frequencies. 
-the Payroll Month (field in cerebro) and Payroll Year (field in Cerebro) held in cerebro for adhoc runs
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__contract_id %}
Unique identifier for each payroll run. Concatenation of Record (Primary Key in cerebro), Last 4 digits of unique Salesforce Account ID (field in Cerebro), Last 4 digits of unique Salesforce Payroll ID (field in cerebro) and 2 digit Country code (dataset in DOMO)
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__contract_start_date %}
First date payroll run recorded for this payroll in system. Derives from the concatenation of Payroll Month (fields in Cerebro) and Payroll Year (fields in Cerebro) with default date as 01 indicating the entry was first filled in cerebro for a specific payroll
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__contract_end_date %}
Last date payroll run recorded for this payroll in system. Derives from the concatenation of Payroll Month (fields in Cerebro) and Payroll Year (fields in Cerebro) with default date as 01 indicating the entry was first filled in cerebro for a specific payroll
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__prm_name_prm_list %}
Person responsible for processing the payroll. 
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__reporting_month %}
Reporting month
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__estimated_payslips %}
Number of payslips in the cycle
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__estimated_employees %}
Number of employees, estimated per month
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__payroll_product %}
The Safeguard payroll product. The values could be:
- Payroll 360: the full suite product with Enterprise customers. It will eventually migrate over to Deel;
- Payroll Express: SMB payroll product, to be replaced by Deel GP;
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__payroll_subproduct %}
The Safeguard payroll sub product, variation of the products
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__payroll_type %}
The type of payroll. It could be REGULAR or OFFCYCLE
{% enddocs %}

{% docs stg_google_sheets_deel__safeguard_payroll_cycles__is_record_backfilled %}
TRUE for records backfilled in the Gsheets (records added for past dates)
{% enddocs %}
