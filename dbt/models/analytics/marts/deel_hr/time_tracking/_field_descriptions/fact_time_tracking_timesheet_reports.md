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

{% docs fact_time_tracking_timesheet_reports__count_timesheet_late_approval_contracts %}
The count of distinct contracts categorized as 'late_approval' and processed during the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_late_approval_failed_attempts %}
The count of failed attempts for 'late_approval' records during the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_late_approval_generation_attempts %}
The count of generation attempts for 'late_approval' records during the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_on_call_contracts %}
The count of distinct contracts categorized as 'on_call' and processed during the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_on_call_failed_attempts %}
The count of failed attempts for 'on_call' records during the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_on_call_generation_attempts %}
The count of generation attempts for 'on_call' records during the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_summary_admin_downloads %}
The sum of 'summary' reports downloaded from the ADMIN portal during the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_summary_contracts %}
The count of distinct contracts categorized as 'summary' and processed during the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_summary_failed_attempts %}
The count of failed attempts for 'summary' records during the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_summary_generation_attempts %}
The count of generation attempts for 'summary' records during the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_summary_prm_downloads %}
The sum of 'summary' reports downloaded from the PRM portal during the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__entity_arr_in_usd %}
The total ARR (Annual Recurring Revenue) in USD for the legal entity during the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_late_approval_prm_downloads %}
The sum of 'late_approval' reports downloaded from the PRM portal during the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_late_approval_admin_downloads %}
The sum of 'late_approval' reports downloaded from the ADMIN portal during the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_on_call_prm_downloads %}
The sum of 'on_call' reports downloaded from the PRM portal during the reporting month.
{% enddocs %}

{% docs fact_time_tracking_timesheet_reports__count_timesheet_on_call_admin_downloads %}
The sum of 'on_call' reports downloaded from the ADMIN portal during the reporting month.
{% enddocs %}
