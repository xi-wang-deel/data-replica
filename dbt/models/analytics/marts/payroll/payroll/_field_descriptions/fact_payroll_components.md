# fact_payroll_components

{% docs fact_payroll_components__entity_mapping_status_id %}
Entity mapping status id
{% enddocs %}

{% docs fact_payroll_components__payroll_component_id %}
Payroll component id
{% enddocs %}

{% docs fact_payroll_components__payroll_legal_entity_id %}
Payroll legal entity id
{% enddocs %}

{% docs fact_payroll_components__country_code %}
Country code for where entity is based

{% enddocs %}

{% docs fact_payroll_components__entity_mapping_status %}
Entity mapping status
{% enddocs %}

{% docs fact_payroll_components__is_legal_entity_mapped %}
Boolean flag indicates whether the legal entity is mapped
{% enddocs %}

{% docs fact_payroll_components__payroll_component_title %}
Payroll component title
{% enddocs %}

{% docs fact_payroll_components__payroll_treatment_description %}
Payroll treatment description
{% enddocs %}

{% docs fact_payroll_components__payroll_component_created_at %}
Payroll component created at timestamp
{% enddocs %}

{% docs fact_payroll_components__unique_key %}
Primary key
{% enddocs %}

{% docs fact_payroll_components__legal_entity_name %}
Legal entity name
{% enddocs %}

{% docs fact_payroll_components__has_g2n_report_last_three_months %}
TRUE identifies the entities with a G2N report in the last three months.
It can be used to identify entities with recent 'active' cycles
{% enddocs %}

{% docs fact_payroll_components__has_g2n_report_last_six_months %}
TRUE identifies the entities with a G2N report in the last six months.
It can be used to identify entities with recent 'active' cycles
{% enddocs %}

{% docs fact_payroll_components__first_payroll_component_created_at %}
Timestmap of the first payroll component creation per entity
{% enddocs %}

{% docs fact_payroll_components__is_component_mapped_in_onboarding %}
TRUE identifies if the entity had the payroll component mapped in onboarding.
The flag is an assumption since don't have data to confirm that the component is mapped exactly during onboarding
and therefore the flag is created comparing the first payroll component date and first parallel cycle start date
{% enddocs %}

{% docs fact_payroll_components__entity_mapped_at %}
Timestamp when the entity was mapped to payroll components. 
Don't have the timestamp of the actual mapping so the field is considering the creation date in the entity mapping data source
{% enddocs %}

{% docs fact_payroll_components__list_allowed_unit_of_measure %}
List of allowed units for a specific payroll component
{% enddocs %}

{% docs fact_payroll_components__last_payroll_report_submitted_at %}
Last client payroll report submission date for an specific entity
{% enddocs %}

{% docs fact_payroll_components__last_regular_cycle_start_date %}
Last regular cycle start date for an specific entity
{% enddocs %}