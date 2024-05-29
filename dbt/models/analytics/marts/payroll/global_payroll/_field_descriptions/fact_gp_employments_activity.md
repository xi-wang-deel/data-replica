

# fact_gp_employments_activity

{% docs fact_gp_employments_activity__contract_oid %}
"Hashed ID for the contract, used on Deel Platform"
{% enddocs %}

{% docs fact_gp_employments_activity__contractor_profile_id %}
"Contractor profile ID"
{% enddocs %}

{% docs fact_gp_employments_activity__employment_id %}
"Employment ID"
{% enddocs %}

{% docs fact_gp_employments_activity__gp_contract_id %}
"External ID of employment contract, in case employment refers to GP employee"
{% enddocs %}

{% docs fact_gp_employments_activity__organization_id %}
"Related id to organization table"
{% enddocs %}

{% docs fact_gp_employments_activity__payroll_event_id %}
"Payroll event identification"
{% enddocs %}

{% docs fact_gp_employments_activity__payroll_legal_entity_id %}
"Entity identification. FK for entity models"
{% enddocs %}

{% docs fact_gp_employments_activity__is_parallel_payroll %}
"Boolean flag to identify if the payroll event is PARALLEL"
{% enddocs %}

{% docs fact_gp_employments_activity__payroll_event_type %}
"Type of Payroll event. It could be REGULAR, PARALLEL or OFFCYCLE"
{% enddocs %}

{% docs fact_gp_employments_activity__unique_key %}
"Table PK. Concatenation of activity date and contract oid"
{% enddocs %}

{% docs fact_gp_employments_activity__activity_date %}
"Calendar date with active contracts"
{% enddocs %}

{% docs fact_gp_employments_activity__start_effective_date %}
"Start date of the contract. A contract may have a payroll days after its effective date and therefore not be considered active by this model on these days"
{% enddocs %}
