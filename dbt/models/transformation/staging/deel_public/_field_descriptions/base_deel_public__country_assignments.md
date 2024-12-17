# base_deel_public__country_assignments

{% docs base_deel_public__country_assignments__admin_profile_id %}
Unique identifier of admin profile that is assigned to the country/role
{% enddocs %}

{% docs base_deel_public__country_assignments__assignment_id %}
Unique ID of the type of role the profile is assigned to. Links to admin_team_assignment_definitions.
{% enddocs %}

{% docs base_deel_public__country_assignments__id %}
Unique ID of the country assignment. This is reset each time an assignment is updated due to the way the engineering is done.
{% enddocs %}

{% docs base_deel_public__country_assignments__country %}
Two letter code of the country linked to the assignment.
{% enddocs %}

{% docs base_deel_public__country_assignments__country_role_profile_unique_key %}
Unique key of the country x assignment_id x admin_profile_id.
{% enddocs %}

{% docs base_deel_public__country_assignments__fivetran_deleted %}
Boolean to indicate if this country_role_profile_unique_key has been deleted
{% enddocs %}

{% docs base_deel_public__country_assignments__fivetran_synced %}
Last time the country_role_profile_unique_key record was synced to fivetran
{% enddocs %}

{% docs base_deel_public__country_assignments__created_at %}
Timestamp when country_role_profile_unique_key record was first created
{% enddocs %}

{% docs base_deel_public__country_assignments__updated_at %}
Timestamp when country_role_profile_unique_key record was last updated
{% enddocs %}

