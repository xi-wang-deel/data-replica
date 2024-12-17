# dim_entity_assignments

{% docs dim_entity_assignments__active_contracts %}
Number of active contracts on this Payroll Legal entity.
Considers contracts where is_active_now = true.
{% enddocs %}

{% docs dim_entity_assignments__active_or_onboarding_contracts %}
Number of active or onboarding contracts on this Payroll Legal entity.
Considers contracts where status in (onboarding, onboarded, in_progress)
{% enddocs %}
