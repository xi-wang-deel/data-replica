# int_on_demand_payroll

{% docs int_on_demand_payroll__last_payout_request_deleted_at %}
Last payout request deleted for each contract and payroll cycles
{% enddocs %}

{% docs int_on_demand_payroll__odp_total_buffer %}
It has a value of one if the odp_payment_processing_sla + odp_payment_settlement_sla + odp_payroll_processing_sla is zero.
When the sum of all ODP SLAs is greater than zero, the value is the sum of the ODP SLAs
{% enddocs %}
