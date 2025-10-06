# int_treasury_reconciliations_snapshot_changes

{% docs int_treasury_reconciliations_snapshot_changes__reconciliation_id %}
TMS reconciliation id
{% enddocs %}

{% docs int_treasury_reconciliations_snapshot_changes__snapshot_row_order %}
Indicates the order of the row in the snapshot, with 1 being the first row recorded for a reconciliation id, and subsequent numbers being created as the snapshot detects changes and adds new rows.
{% enddocs %}

{% docs int_treasury_reconciliations_snapshot_changes__changed_data_json %}
JSON object holding the data that changed vs the previous version. If a specific column did not change, it will not be included here. Columns that changed will hold a new and old value in the json format.
{% enddocs %}

{% docs int_treasury_reconciliations_snapshot_changes__dbt_valid_from %}
Date the reconciliation id was valid from, coming from the snapshot
{% enddocs %}

{% docs int_treasury_reconciliations_snapshot_changes__dbt_valid_to %}
Date the reconciliation id was valid to, coming from the snapshot
{% enddocs %}

{% docs int_treasury_reconciliations_snapshot_changes__change_recorded_at %}
Date the record change was detected. Comes from the dbt updated at column created in the snapshot
{% enddocs %}

{% docs int_treasury_reconciliations_snapshot_changes__changed_fields %}
Changed fields as a string
{% enddocs %}