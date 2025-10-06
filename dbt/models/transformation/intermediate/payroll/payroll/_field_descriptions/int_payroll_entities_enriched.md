# int_payroll_entities_enriched

{% docs int_payroll_entities_enriched__organization_id %}
Reference to organization models
{% enddocs %}

{% docs int_payroll_entities_enriched__payroll_legal_entity_id %}
Table PK. Entity admin identification
{% enddocs %}

{% docs int_payroll_entities_enriched__count_active_payroll_settings %}
Number of active payroll settings. This is the same as the number of active payroll group 
{% enddocs %}

{% docs int_payroll_entities_enriched__count_deactivated_payroll_settings %}
Number of deactivated payroll settings. This is the same as the number of deactivated payroll group
{% enddocs %}

{% docs int_payroll_entities_enriched__payroll_legal_entity_name %}
Name of the entity
{% enddocs %}

{% docs int_payroll_entities_enriched__first_payroll_setting_created_at %}
First payroll settings and pay group creation date
{% enddocs %}

{% docs int_payroll_entities_enriched__first_payroll_setting_deactivation_at %}
First payroll settings and pay group deactivation date
{% enddocs %}

{% docs int_payroll_entities_enriched__last_payroll_setting_created_at %}
Last payroll settings and pay group creation date
{% enddocs %}

{% docs int_payroll_entities_enriched__last_payroll_setting_deactivation_at %}
Last payroll settings and pay group deactivation date
{% enddocs %}

{% docs int_payroll_entities_enriched__usp_enabled_at %}
Date on which the USP (embedded) payroll was activated for the entity. This is the timestamp for the first vendor of the USP entity.
If the timestamp is not present in the vendor mapping history table, the USP enablement date will be the first payroll setting created for the entity
{% enddocs %}

{% docs int_payroll_entities_enriched__first_gp_cycle_start_date %}
First cycle start date for GP payroll cycles regardless of the type of payroll (regular, off cycle, etc...)
{% enddocs %}

{% docs int_payroll_entities_enriched__first_gp_regular_cycle_start_date %}
First cycle start date for GP REGULAR payroll cycles
{% enddocs %}

{% docs int_payroll_entities_enriched__first_eor_cycle_start_date %}
First cycle start date for EOR payroll cycles regardless of the type of payroll (regular, off cycle, etc...)
{% enddocs %}

{% docs int_payroll_entities_enriched__first_eor_regular_cycle_start_date %}
First cycle start date for EOR REGULAR payroll cycles
{% enddocs %}

{% docs int_payroll_entities_enriched__first_peo_cycle_start_date %}
First cycle start date for PEO payroll cycles regardless of the type of payroll (regular, off cycle, etc...)
{% enddocs %}

{% docs int_payroll_entities_enriched__first_peo_regular_cycle_start_date %}
First cycle start date for PEO REGULAR payroll cycles
{% enddocs %}

{% docs int_payroll_entities_enriched__first_regular_payroll_event_id %}
The payroll event ID of the entity first regular payroll cycle
{% enddocs %}