# stg_deel_time_tracking__contract_schedule_history

{% docs stg_deel_time_tracking__contract_schedule_history__schedule_id %}
FK to schedules
{% enddocs %}

{% docs stg_deel_time_tracking__contract_schedule_history__contract_schedule_history_id %}
PF of the table
{% enddocs %}

{% docs stg_deel_time_tracking__contract_schedule_history__organization_id %}
FK to organizations
{% enddocs %}

{% docs stg_deel_time_tracking__contract_schedule_history__contract_id %}
FK to contracts
{% enddocs %}

{% docs stg_deel_time_tracking__contract_schedule_history__work_schedule_rules_version %}
The version of the work schedule rules that were active for the contract during this period.
{% enddocs %}

{% docs stg_deel_time_tracking__contract_schedule_history__effective_to %}
The timestamp marking the end of the period when this schedule version was valid. A NULL value indicates this is the currently active schedule.
{% enddocs %}

{% docs stg_deel_time_tracking__contract_schedule_history__updated_at %}
The timestamp indicating when this record was last modified in the source system.
{% enddocs %}

{% docs stg_deel_time_tracking__contract_schedule_history__effective_from %}
The timestamp marking the beginning of the period when this schedule version was valid.
{% enddocs %}

{% docs stg_deel_time_tracking__contract_schedule_history__created_at %}
Timestamp the record was created.
{% enddocs %}
