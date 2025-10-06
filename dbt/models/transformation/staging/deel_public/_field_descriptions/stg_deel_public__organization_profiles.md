# stg_deel_public__organization_profiles

{% docs deel_public__organization_profiles__team_role_latest %}
Dimension that identifies the team role assigned to an user profile based on the latest role held
{% enddocs %}

{% docs deel_public__organization_profiles__org_role_latest %}
Dimension that identifies the organization role assigned to an user profile based on the latest role held (both 'Normal' and 'Organization_Admin' items)
{% enddocs %}

{% docs deel_public__organization_profiles__surrogate_key %}
Surrogate key created from profile_id and organization_id. 
Added to be tested against uniqueness & non null in case fivetran fail to update the _fivetran_deleted field
{% enddocs %}
