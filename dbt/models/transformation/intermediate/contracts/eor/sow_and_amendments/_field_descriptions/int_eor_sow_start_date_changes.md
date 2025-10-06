# int_eor_sow_start_date_changes

{% docs int_eor_sow_start_date_changes__contract_id %}
Contract ID of contract whose start date was changed
{% enddocs %}

{% docs int_eor_sow_start_date_changes__contract_oid %}
Contract OID of contract whose start date was changed
{% enddocs %}

{% docs int_eor_sow_start_date_changes__eor_contract_id %}
EOR Contract ID of contract whose start date was changed
{% enddocs %}

{% docs int_eor_sow_start_date_changes__eor_sow_id %}
SOW ID of the SOW in which the start date was changed
{% enddocs %}

{% docs int_eor_sow_start_date_changes__start_date_change_reason %}
Reason that start date was changed. Does not include amendments requested by the client
{% enddocs %}

{% docs int_eor_sow_start_date_changes__unique_key %}
Unique identifier of the start date change event
{% enddocs %}

{% docs int_eor_sow_start_date_changes__new_start_date %}
New start date after change
{% enddocs %}

{% docs int_eor_sow_start_date_changes__previous_start_date %}
Previous start date before change. If null, then the start date is unknown.
{% enddocs %}

{% docs int_eor_sow_start_date_changes__start_date_pushed_at %}
When start date was changed (Or, when snapshot was taken that late_start_date changed)
{% enddocs %}