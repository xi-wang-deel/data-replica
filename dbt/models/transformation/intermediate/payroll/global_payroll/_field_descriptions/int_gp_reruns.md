# int_gp_reruns

{% docs int_gp_reruns__unique_key %}
Concatenation of payroll event ID and payroll event version
{% enddocs %}

{% docs int_gp_reruns__payroll_event_id %}
Identification of payroll cycle with a payroll change (rerun)
{% enddocs %}

{% docs int_gp_reruns__cycle_change_reason %}
The reason for change (rerun) in the cycle
{% enddocs %}

{% docs int_gp_reruns__payroll_event_version %}
The version of payroll cycle the change reason (rerun) is requested
{% enddocs %}

{% docs int_gp_reruns__is_change_charged %}
TRUE if the change reason (rerun) should be charged.
Deel drive changes are not charged while changes requested by the client are.
If the reason is 'other', the PRM decide whether to charge or not
{% enddocs %}

{% docs int_gp_reruns__global_rerun_fee_flat %}
The fee for global rerun 
{% enddocs %}

{% docs int_gp_reruns__payroll_legal_entity_id %}
The entity ID of the payroll cycle with rerun
{% enddocs %}

{% docs int_gp_reruns__invoice_oid %}
Invoice OID that the rerun was charged
{% enddocs %}

{% docs int_gp_reruns__cycle_change_reason_original %}
The unparsed version of the cycle change reason
{% enddocs %}

{% docs int_gp_reruns__change_reason_detail %}
The details of why the cycle has been reran
{% enddocs %}
