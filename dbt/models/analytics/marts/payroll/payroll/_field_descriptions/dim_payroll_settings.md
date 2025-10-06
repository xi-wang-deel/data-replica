# dim_payroll_settings

{% docs dim_payroll_settings__has_entity_multiple_active_settings %}
TRUE if the entity have two or more active payroll settings. Dimension at entity level
{% enddocs %}

{% docs dim_payroll_settings__live_entities_at_deactivation %}
Represents the number of active or "live" entities from an organization at the moment of deactivation of one entity.
{% enddocs %}

{% docs dim_payroll_settings__is_submission_documents_enabled %}
Feature flag that represents if the feature with document submissions enabled or not
{% enddocs %}

{% docs dim_payroll_settings__submission_documents_feature_created_at %}
Timestamp when submission documents feature has been created
{% enddocs %}

{% docs dim_payroll_settings__submission_documents_feature_updated_at %}
Timestamp when submission documents feature has been updated
{% enddocs %}

{% docs dim_payroll_settings__pay_day %}
The payment days for cycles. Cycles with frequency higher than monthly has two or more payment days
{% enddocs %}