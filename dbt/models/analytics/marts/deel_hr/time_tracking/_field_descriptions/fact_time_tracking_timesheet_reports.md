# fact_time_tracking_timesheet_reports

{% docs fact_time_tracking_timesheet_reports__unique_key %}
Unique primary key of the model consisting of organization_id, legal_entity_id, reporting_month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__legal_entity_id %}
This is the legal entity id that the worker is doing the work for.
Always shows the client LE entity that the contract is associated with for all contract types.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__organization_id %}
Related id to the organization table. Unique identifier of an organization.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_contracts %}
The count of distinct contracts associated with the timesheet records for the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_late_approval_records %}
The sum of records categorized as 'late_approval' for the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_on_call_records %}
The sum of records categorized as 'on-call' for the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_payroll_cycles %}
The count of distinct payroll cycles associated with the timesheet records for the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_summary_records %}
The sum of records categorized as 'summary' for the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__reporting_month %}
The reporting month, derived by truncating the event timestamp to the month level.
{% enddocs %}