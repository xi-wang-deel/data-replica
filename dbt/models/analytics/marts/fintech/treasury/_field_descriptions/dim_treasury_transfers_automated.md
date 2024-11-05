# dim_treasury_transfers_automated

{% docs dim_treasury_transfers_automated__transfers_id %}
PK - Unique identifier of the transfer
{% enddocs %}

{% docs dim_treasury_transfers_automated__has_gp_eor_funding_task %}
Boolean indicating if the destination financial account has already received any gp or eor funding task.
{% enddocs %}

{% docs dim_treasury_transfers_automated__is_transfer_after_mapping %}
Boolean indicating if the transfer was performed after the financial account mapping was created.
{% enddocs %}

{% docs dim_treasury_transfers_automated__is_transfer_after_first_funding_task %}
Boolean indicating if the transfer was performed after at least one funding task has been initiated for the destination financial account.
{% enddocs %}

{% docs dim_treasury_transfers_automated__is_transfer_automated %}
Boolean indicating if the transfer was automated. True if creator_type = 'System'.
{% enddocs %}

{% docs dim_treasury_transfers_automated__is_eor_gp_automated_transfer %}
Boolean indicating if the transfer was automated for and eor or gp funding task. The following 4 fields need to be true: has_gp_eor_funding_task, is_transfer_after_mapping, is_transfer_after_first_funding_task, is_transfer_automated. 
{% enddocs %}

{% docs dim_treasury_transfers_automated__is_eor_gp_eligible_transfer %}
Boolean indicating if the transfer could have been automated for and eor or gp funding task. The following 3 fields need to be true: has_gp_eor_funding_task, is_transfer_after_mapping, is_transfer_after_first_funding_task.
{% enddocs %}

{% docs dim_treasury_transfers_automated__mapping_created_at %}
Timestamp of the mapping creation or the destination financial account.
{% enddocs %}

{% docs dim_treasury_transfers_automated__first_funding_task_created_at %}
Timestamp of the first funding task for the destination financial account.
{% enddocs %}