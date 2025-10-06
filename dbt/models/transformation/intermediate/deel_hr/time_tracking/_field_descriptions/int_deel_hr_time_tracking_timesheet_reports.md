# int_deel_hr_time_tracking_timesheet_reports

{% docs int_deel_hr_time_tracking_timesheet_reports__contract_id %}
Numerical contract ID from Deel platform. Unique identifier of the contract and FK to other tables.
{% enddocs %}

{% docs int_deel_hr_time_tracking_timesheet_reports__contract_oid %}
Hashed ID for the contract, used on Deel Platform.Unique identifier of the contract and FK to other tables.
{% enddocs %}

{% docs int_deel_hr_time_tracking_timesheet_reports__organization_id %}
Related id to the organization table. Unique identifier of an organization.
{% enddocs %}

{% docs int_deel_hr_time_tracking_timesheet_reports__payroll_cycle_id %}
The unique identifier for the payroll cycle related to the timesheet report.
{% enddocs %}

{% docs int_deel_hr_time_tracking_timesheet_reports__event_timestamp %}
The timestamp when the webhook event occurred.
{% enddocs %}

{% docs int_deel_hr_time_tracking_timesheet_reports__data_source %}
The source of the data used in the timesheet report.
{% enddocs %}

{% docs int_deel_hr_time_tracking_timesheet_reports__event_type %}
The type of event that triggered the webhook.
{% enddocs %}

{% docs int_deel_hr_time_tracking_timesheet_reports__interpretation_category %}
The category used to interpret the data in the timesheet report.
{% enddocs %}

{% docs int_deel_hr_time_tracking_timesheet_reports__org_country_full_name %}
Full name of the org country
{% enddocs %}

{% docs int_deel_hr_time_tracking_timesheet_reports__records_count %}
The number of records included in the timesheet report.
{% enddocs %}

{% docs int_deel_hr_time_tracking_timesheet_reports__unique_key %}
A unique identifier for the record, consisting of a combination of 'contract_id', 'payroll_cycle_id', 'interpretation_category
{% enddocs %}