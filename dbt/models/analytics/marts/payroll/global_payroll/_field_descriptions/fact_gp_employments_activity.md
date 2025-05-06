# fact_gp_employments_activity

{% docs fact_gp_employments_activity__contractor_profile_id %}
"Contractor profile ID. It is named as worker_profile_id in contract models"
{% enddocs %}

{% docs fact_gp_employments_activity__gp_contract_id %}
"External ID of employment contract, in case employment refers to GP employee. It is the contract ID in contract models"
{% enddocs %}

{% docs fact_gp_employments_activity__is_parallel_payroll %}
"Boolean flag to identify if the payroll event is PARALLEL"
{% enddocs %}

{% docs fact_gp_employments_activity__unique_key %}
"Table PK. Concatenation of activity date, contract oid and payroll_event_id"
{% enddocs %}

{% docs fact_gp_employments_activity__activity_date %}
"Calendar date with active contracts"
{% enddocs %}

{% docs fact_gp_employments_activity__start_effective_date %}
"Start date of the contract. A contract may have a payroll days after its effective date and therefore not be considered active by this model on these days"
{% enddocs %}

{% docs fact_gp_employments_activity__monthly_contract_status %}
"Custom contract status of the contract on the specific month"
{% enddocs %}
