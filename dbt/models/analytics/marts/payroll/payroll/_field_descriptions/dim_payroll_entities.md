# dim_payroll_entities

{% docs dim_payroll_entities__icp_id %}
FK for ICP database
{% enddocs %}

{% docs dim_payroll_entities__organization_id %}
FK for organization model
{% enddocs %}

{% docs dim_payroll_entities__payroll_legal_entity_id %}
Entity ID identification. Fk for entity model
{% enddocs %}

{% docs dim_payroll_entities__country_code %}
Entity country code, alpha-2 format
{% enddocs %}

{% docs dim_payroll_entities__cycle_type %}
The frequency with which payroll occurs. It could be WEEKLY, BIWEEKLY, MONTHLY, BIMONTHLY, etc
{% enddocs %}

{% docs dim_payroll_entities__is_gp_expenses_enabled %}
TRUE if gp expenses is enabled for gp entities
{% enddocs %}

{% docs dim_payroll_entities__is_payroll_entity_active %}
TRUE if the entity has a payroll cycle created
{% enddocs %}

{% docs dim_payroll_entities__is_payroll_entity_setting_active %}
TRUE if entity has a payroll settings active
{% enddocs %}

{% docs dim_payroll_entities__legal_entity_name %}
Entity name
{% enddocs %}

{% docs dim_payroll_entities__payment_method %}
Payment method for the entity last payroll cycle. The payment method can be changed with each payroll run 
{% enddocs %}

{% docs dim_payroll_entities__created_at %}
Entity creation timestamp
{% enddocs %}

{% docs dim_payroll_entities__switched_to_deel_payment_date %}
Date of payment switch from SELF to DEEL
{% enddocs %}

{% docs dim_payroll_entities__updated_at %}
Date on which the entity's information was last updated
{% enddocs %}

{% docs dim_payroll_entities__payroll_settings_id %}
Reference to payroll settings table
{% enddocs %}

{% docs dim_payroll_entities__has_payroll_vendor_integration %}
TRUE when the entity has a payroll vendor integration
{% enddocs %}

{% docs dim_payroll_entities__is_payroll_vendor_integration_supported %}
TRUE if the entity's country support vendor integration
{% enddocs %}

{% docs dim_payroll_entities__has_contract_oid_conversion_enabled %}
TRUE if the entity's contract oid conversion feature is enabled
{% enddocs %}

{% docs dim_payroll_entities__has_entity_payroll_component_enabled %}
TRUE if the entity has payroll component enabled
{% enddocs %}

{% docs dim_payroll_entities__first_mapped_to_payroll_component_at %}
The timestamp of when the entity has the their first payroll component mapped
{% enddocs %}

{% docs dim_payroll_entities__has_regular_cycle_closed %}
TRUE for entities with at least one REGULAR payroll cycle with CLOSED status
{% enddocs %}

{% docs dim_payroll_entities__expenses_categories_last_updated_by_id %}
Profile id of the user who updated the last time expenses component mapping
{% enddocs %}

{% docs dim_payroll_entities__expenses_categories_last_updated_by_email %}
Email of the user who updated the last time expenses component mapping
{% enddocs %}

{% docs dim_payroll_entities__expenses_categories_last_updated_by_name %}
Name of the user who updated the last time expenses component mapping
{% enddocs %}

{% docs dim_payroll_entities__expenses_component_mapping_status %}
Current status for the categories mapping in expenses components. Can be MAPPED, UNMAPPED or PARTIAL
{% enddocs %}

{% docs dim_payroll_entities__count_expenses_categories_mapped %}
Number of categories mapped for the payroll components
{% enddocs %}

{% docs dim_payroll_entities__expenses_categories_last_updated_at %}
Timestamp when expenses component mapping has been updated for the last time
{% enddocs %}
