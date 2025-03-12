# dim_treasury_transfers_automated

{% docs dim_treasury_transfers_automated__transfers_id %}
PK - Unique identifier of the transfer
{% enddocs %}

{% docs dim_treasury_transfers_automated__has_gp_eor_funding_task %}
EOR & GP - Boolean indicating if the destination financial account has already received any gp or eor funding task.
{% enddocs %}

{% docs dim_treasury_transfers_automated__is_eor_gp_transfer_after_mapping %}
EOR & GP - Boolean indicating if the transfer was performed after the financial account mapping was created.
{% enddocs %}

{% docs dim_treasury_transfers_automated__is_eor_gp_transfer_after_first_funding_task %}
EOR & GP - Boolean indicating if the transfer was performed after at least one funding task has been initiated for the destination financial account.
{% enddocs %}

{% docs dim_treasury_transfers_automated__is_transfer_automated %}
Boolean indicating if the transfer was automated. True if creator_type = 'System'.
{% enddocs %}

{% docs dim_treasury_transfers_automated__is_eor_gp_automated_transfer %}
EOR & GP - Boolean indicating if the transfer was automated for and eor or gp funding task. The following 4 fields need to be true: has_gp_eor_funding_task, is_transfer_after_mapping, is_transfer_after_first_funding_task, is_transfer_automated. 
{% enddocs %}

{% docs dim_treasury_transfers_automated__is_eor_gp_eligible_transfer %}
EOR & GP - Boolean indicating if the transfer could have been automated for and eor or gp funding task. The following 3 fields need to be true: has_gp_eor_funding_task, is_transfer_after_mapping, is_transfer_after_first_funding_task.
{% enddocs %}

{% docs dim_treasury_transfers_automated__eor_gp_mapping_created_at %}
EOR & GP - Timestamp of the mapping creation or the destination financial account.
{% enddocs %}

{% docs dim_treasury_transfers_automated__eor_gp_funding_task_created_at %}
EOR & GP - Timestamp of the first funding task for the destination financial account.
{% enddocs %}

{% docs dim_treasury_transfers_automated__ic_authorization %}
IC - String indicating what type of authorization is required.
{% enddocs %}

{% docs dim_treasury_transfers_automated__has_ic_sweep_rules %}
IC - Boolean indicating if the destination financial account has a sweep rules.
{% enddocs %}

{% docs dim_treasury_transfers_automated__is_ic_transfer_after_sweep_rule_creation %}
IC - Boolean indicating if the transfer is done after the sweep rule creation.
{% enddocs %}

{% docs dim_treasury_transfers_automated__is_ic_automated_transfer %}
IC - Boolean indicating if the transfer is automated (created after a sweep rule was created & creator_type = System).
{% enddocs %}

{% docs dim_treasury_transfers_automated__is_ic_eligible_transfer %}
IC - Boolean indicating if the transfer is eligible to be automated (created after a sweep rule was created).
{% enddocs %}

{% docs dim_treasury_transfers_automated__ic_sweep_rule_created_at %}
IC - Timestamp of the sweep rule creation.
{% enddocs %}