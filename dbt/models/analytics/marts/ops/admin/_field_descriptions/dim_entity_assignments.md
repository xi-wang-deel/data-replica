# dim_entity_assignments

{% docs dim_entity_assignments__assigned_user_id %}
Unique identifier of the Deel user linked to the assigned profile.
{% enddocs %}

{% docs dim_entity_assignments__assigned_email %}
Work email address of the assigned profile.
{% enddocs %}

{% docs dim_entity_assignments__assigned_full_name %}
Full name of the assigned profile.
{% enddocs %}

{% docs dim_entity_assignments__is_assigned_country_payroll_role %}
Indicates if the assigned profile has a corresponding assignment in the country level assignment table. 
{% enddocs %}

{% docs dim_entity_assignments__is_assigned_profile_active %}
Indicates if the assigned profile is currently active.
{% enddocs %}

{% docs dim_entity_assignments__active_contracts %}
Number of active contracts on this Payroll Legal entity.
Considers contracts where is_active_now = true.
{% enddocs %}

{% docs dim_entity_assignments__active_or_onboarding_contracts %}
Number of active or onboarding contracts on this Payroll Legal entity.
Considers contracts where status in (onboarding, onboarded, in_progress)
{% enddocs %}
