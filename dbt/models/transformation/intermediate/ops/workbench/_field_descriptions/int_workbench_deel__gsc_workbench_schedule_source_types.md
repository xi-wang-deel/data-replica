# int_workbench_deel__gsc_workbench_schedule_source_types

{% docs int_workbench_deel_gsc_workbench_schedule_source_types__schedule_source_type_key %}
Surrogate key combining schedule ID, workbench source type, and valid from date to uniquely identify each source type configuration
{% enddocs %}

{% docs int_workbench_deel_gsc_workbench_schedule_source_types__workbench_source_type %}
Individual Workbench source type that can be handled during this schedule (e.g., "ONBOARDING_EA_SIGNING", "POA")
{% enddocs %}

{% docs int_workbench_deel_gsc_workbench_schedule_source_types__source_type_valid_from %}
Start date when this source type configuration becomes valid for the schedule. Defaults to 1900-01-01 when no start date is specified
{% enddocs %}

{% docs int_workbench_deel_gsc_workbench_schedule_source_types__source_type_valid_to %}
End date when this source type configuration is no longer valid for the schedule. Defaults to 9999-12-31 for ongoing validity
{% enddocs %}