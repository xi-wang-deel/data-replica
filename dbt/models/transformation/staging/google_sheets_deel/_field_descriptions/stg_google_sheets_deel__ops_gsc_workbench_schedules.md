# stg_google_sheets_deel__ops_gsc_workbench_schedules

{% docs stg_google_sheets_deel_ops_gsc_workbench_schedules__gsc_workbench_schedule_id %}
Ingest row number, serving as the unique identifier for each GSC workbench schedule record
{% enddocs %}

{% docs stg_google_sheets_deel_ops_gsc_workbench_schedules__agent_name %}
Name of the GSC agent assigned to the schedule window
{% enddocs %}

{% docs stg_google_sheets_deel_ops_gsc_workbench_schedules__agent_email %}
Email of the GSC agent assigned to the schedule window
{% enddocs %}

{% docs stg_google_sheets_deel_ops_gsc_workbench_schedules__schedule_start_date %}
Start date of the schedule assignment
{% enddocs %}

{% docs stg_google_sheets_deel_ops_gsc_workbench_schedules__schedule_end_date %}
End date of the schedule assignment
{% enddocs %}

{% docs stg_google_sheets_deel_ops_gsc_workbench_schedules__schedule_start_time %}
Start time of the schedule assignment
{% enddocs %}

{% docs stg_google_sheets_deel_ops_gsc_workbench_schedules__schedule_end_time %}
End time of the schedule assignment
{% enddocs %}

{% docs stg_google_sheets_deel_ops_gsc_workbench_schedules__schedule_start_timestamp_utc %}
Start timestamp (UTC) of the schedule window, created from schedule_start_date and schedule_start_time
{% enddocs %}

{% docs stg_google_sheets_deel_ops_gsc_workbench_schedules__schedule_end_timestamp_utc %}
End timestamp (UTC) of the schedule window, created from schedule_end_date and schedule_end_time
{% enddocs %}

{% docs stg_google_sheets_deel_ops_gsc_workbench_schedules__schedule_name %}
Friendly name for the schedule configuration (e.g., "GSC ONB Watchman").
{% enddocs %}

{% docs stg_google_sheets_deel_ops_gsc_workbench_schedules__workbench_source_types %}
Semistructured list (JSON) of Workbench source types associated to this schedule window; used to match
Workbench tasks to the expected watchman coverage.
{% enddocs %}

{% docs stg_google_sheets_deel_ops_gsc_workbench_schedules__data_ingested_at %}
Timestamp indicating when this record was ingested from the source Google Sheet
{% enddocs %}


