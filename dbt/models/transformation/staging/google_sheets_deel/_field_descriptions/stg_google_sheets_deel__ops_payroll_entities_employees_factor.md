# stg_google_sheets_deel__ops_payroll_entities_employees_factor

{% docs stg_google_sheets_deel__ops_payroll_entities_employees_factor__payroll_entities_employees_factor_id %}
Unique identifier for each payroll entities employees factor record, generated from employees range and validity dates
{% enddocs %}

{% docs stg_google_sheets_deel__ops_payroll_entities_employees_factor__employees_from %}
Minimum number of employees in the range for this factor adjustment
{% enddocs %}

{% docs stg_google_sheets_deel__ops_payroll_entities_employees_factor__employees_to %}
Maximum number of employees in the range for this factor adjustment
{% enddocs %}

{% docs stg_google_sheets_deel__ops_payroll_entities_employees_factor__factor_adjustment %}
Normalization factor used to adjust the workload calculation for entities within this employee range. For example, entities with 1-9 employees count as 1.0, while entities with 10-19 employees count as 1.47
{% enddocs %}

{% docs stg_google_sheets_deel__ops_payroll_entities_employees_factor__valid_from_date %}
Start date when this factor adjustment becomes effective, allowing for historical tracking of factor definition changes over time
{% enddocs %}

{% docs stg_google_sheets_deel__ops_payroll_entities_employees_factor__valid_to_date %}
End date when this factor adjustment is no longer effective, enabling snapshot-like versioning of factor definitions
{% enddocs %}

{% docs stg_google_sheets_deel__ops_payroll_entities_employees_factor__data_ingested_at %}
Timestamp indicating when this record was ingested from the source Google Sheet
{% enddocs %}