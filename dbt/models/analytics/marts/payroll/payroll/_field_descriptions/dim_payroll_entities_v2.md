# dim_payroll_entities_v2

{% docs dim_payroll_entities_v2__first_parallel_payroll_event_id %}
The payroll cycle ID of the entity's first parallel payroll cycle. Not all entities have a parallel cycle
{% enddocs %}

{% docs dim_payroll_entities_v2__first_payroll_event_id %}
The payroll cycle ID of the entity's first payroll cycle. Not all entities with settings created have a payroll cycle
{% enddocs %}

{% docs dim_payroll_entities_v2__first_regular_payroll_event_id %}
The payroll cycle ID of the entity's first regular payroll cycle. Not all entities with settings created have a regular payroll cycle
{% enddocs %}

{% docs dim_payroll_entities_v2__last_payroll_event_id %}
The payroll cycle ID of the entity's last payroll cycle. Not all entities with settings created have a payroll cycle
{% enddocs %}

{% docs dim_payroll_entities_v2__last_regular_payroll_event_id %}
The payroll cycle ID of the entity's last regular payroll cycle. Not all entities with settings created have a payroll cycle
{% enddocs %}

{% docs dim_payroll_entities_v2__payroll_legal_entity_id %}
The legal entity ID of the entity with a payroll settings created
{% enddocs %}

{% docs dim_payroll_entities_v2__payroll_organization_id %}
The organization ID of the entity running the payroll
{% enddocs %}

{% docs dim_payroll_entities_v2__active_payroll_type %}
The entity's payroll type active. An entity could not have more than one payroll type active at the same time  
{% enddocs %}

{% docs dim_payroll_entities_v2__count_payroll_contracts_active %}
Number of active contracts running a payroll, which includes the contract types EOR, PEO and GP (USP is included in GP).
The number in this field could be different from the entity's total active contracts since it is only considering the contracts running a payroll
    and an entity could have other contract types that don't have a payroll, eg IC, HRIS contract types
{% enddocs %}

{% docs dim_payroll_entities_v2__gp__pam_entity_ownership %}
The responsible for the entity cycles from now, which could be the PRM or PIM. It is the "ownership" data point in PAM admin url, section GP ENTITIES.
Only valide for GP, USP and PAYROLL_CONNECT entity types.
{% enddocs %}

{% docs dim_payroll_entities_v2__has_active_payroll_settings %}
TRUE if the payroll entity has at least one payroll settings active
{% enddocs %}

{% docs dim_payroll_entities_v2__has_cycle_last_complete_day %}
TRUE if the payroll entity has a cycle created in the last complete day (yesterday). Does not mean the cycle is running, only means that is created
{% enddocs %}

{% docs dim_payroll_entities_v2__non_active_payroll_type %}
String list of all inactive entity's payroll types
{% enddocs %}

{% docs dim_payroll_entities_v2__payroll_legal_entity_country_code %}
Payroll legal entity country code in alpha-2 format
{% enddocs %}

{% docs dim_payroll_entities_v2__payroll_legal_entity_name %}
Payroll legal entity name
{% enddocs %}

{% docs dim_payroll_entities_v2__payroll_legal_entity_payment_method %}
The payment method of the payroll legal entity
{% enddocs %}

{% docs dim_payroll_entities_v2__payroll_legal_entity_region %}
Payroll region of the payroll legal entity 
{% enddocs %}

{% docs dim_payroll_entities_v2__payroll_legal_entity_region_tier %}
Payroll region tier of the payroll legal entity
{% enddocs %}

{% docs dim_payroll_entities_v2__payroll_legal_entity_subregion %}
Payroll subregion of the payroll legal entity
{% enddocs %}

{% docs dim_payroll_entities_v2__first_cycle_start_date %}
The cycle start date of the entity's first cycle
{% enddocs %}

{% docs dim_payroll_entities_v2__first_parallel_cycle_start_date %}
The cycle start date of the entity's first parallel cycle
{% enddocs %}

{% docs dim_payroll_entities_v2__first_regular_cycle_start_date %}
The cycle start date of the entity's first regular cycle
{% enddocs %}

{% docs dim_payroll_entities_v2__last_cycle_start_date %}
The cycle start date of the entity's last cycle
{% enddocs %}

{% docs dim_payroll_entities_v2__last_regular_cycle_start_date %}
The cycle start date of the entity's last regular cycle
{% enddocs %}

{% docs dim_payroll_entities_v2__payroll_entity_created_at %}
Date when the entity was created in Deel database
{% enddocs %}

{% docs dim_payroll_entities_v2__has_g2n_cycle_last_complete_day %}
TRUE if the payroll entity has a cycle with G2N created in the last complete day (yesterday). 
It is a good dimension to identify if the entity has a cycle running in the actual date
{% enddocs %}

{% docs dim_payroll_entities_v2__expenses_categories_last_updated_by_id %}
Profile id of the user who updated the last time expenses component mapping
{% enddocs %}

{% docs dim_payroll_entities_v2__expenses_categories_last_updated_by_email %}
Email of the user who updated the last time expenses component mapping
{% enddocs %}

{% docs dim_payroll_entities_v2__expenses_categories_last_updated_by_name %}
Name of the user who updated the last time expenses component mapping
{% enddocs %}

{% docs dim_payroll_entities_v2__expenses_component_mapping_status %}
Current status for the categories mapping in expenses components. Can be MAPPED, UNMAPPED or PARTIAL
{% enddocs %}

{% docs dim_payroll_entities_v2__count_expenses_categories_mapped %}
Number of categories mapped for the payroll components
{% enddocs %}

{% docs dim_payroll_entities_v2__expenses_categories_last_updated_at %}
Timestamp when expenses component mapping has been updated for the last time
{% enddocs %}

{% docs dim_payroll_entities_v2__list_tag_name %}
The list of entity admin tags
{% enddocs %}

{% docs dim_payroll_entities_v2__list_eor_prm_email %}
The list of emails for EOR PRM values in PAM
{% enddocs %}

{% docs dim_payroll_entities_v2__list_gp_prm_email %}
The list of emails for GP PRM values in PAM
{% enddocs %}

{% docs dim_payroll_entities_v2__list_prm_email %}
The list of emails for PRM values in PAM
{% enddocs %}

{% docs dim_payroll_entities_v2__list_prm_backup_email %}
The list of emails for PRM Backup values in PAM
{% enddocs %}

{% docs dim_payroll_entities_v2__list_sgp_prm_email %}
The list of emails for SGP PRM values in PAM
{% enddocs %}

{% docs dim_payroll_entities_v2__list_csm_email %}
The list of emails for CSM values in PAM
{% enddocs %}

{% docs dim_payroll_entities_v2__list_peo_csm_email %}
The list of emails for PEO CSM values in PAM
{% enddocs %}

{% docs dim_payroll_entities_v2__is_entity_country_deel_local_enabled %}
TRUE for entities with country with Deel Local enabled. To identify the cycle with DL enabled, check the cycle model.
Values hard-coded from the SOT https://docs.google.com/spreadsheets/d/1ybHwOoa_0VMuxKTj_s4Xqf8NexIPlRiRmG7b030-x8Y/edit?gid=1255899078#gid=1255899078
{% enddocs %}
