# dim_country_assignments

{% docs dim_country_assignments__assigned_user_id %}
Unique identifier of the Deel user linked to the assigned profile.
{% enddocs %}

{% docs dim_country_assignments__assigned_email %}
Work email address of the assigned profile.
{% enddocs %}

{% docs dim_country_assignments__assigned_full_name %}
Full name of the assigned profile.
{% enddocs %}

{% docs dim_country_assignments__eor_active_contracts %}
Number of active EOR contracts in this country.
Uses contract_type_main = 'eor' and "employment country" from int_contracts.
{% enddocs %}

{% docs dim_country_assignments__gp_active_contracts %}
Number of active GP contracts in this country.
Uses contract_type_main = 'gp' and "employment country" from int_contracts.
{% enddocs %}

{% docs dim_country_assignments__ic_active_contracts %}
Number of active IC contracts in this country.
Uses contract_type_main = 'ic' and "employment country" from int_contracts.
{% enddocs %}

{% docs dim_country_assignments__is_assigned_profile_active %}
Indicates if the assigned profile has a corresponding assignment in the country level assignment table. 
{% enddocs %}

{% docs dim_country_assignments__peo_active_contracts %}
Number of active PEO contracts in this country.
Uses contract_type_main = 'peo' and "employment country" from int_contracts.
{% enddocs %}
