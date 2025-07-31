# base_deel_public__admin_profile_entities

{% docs base_deel_public__admin_profile_entities__admin_profile_id %}
Unique identifier of admin profile that is assigned to the entity
{% enddocs %}

{% docs base_deel_public__admin_profile_entities__id %}
Unique ID of the country assignment. This is reset each time an assignment is updated due to the way the engineering is done.
{% enddocs %}

{% docs base_deel_public__admin_profile_entities__legal_entity_id %}
Unique ID of the legal entity that is linked to the assignment
{% enddocs %}

{% docs base_deel_public__admin_profile_entities__entity_role_profile_unique_key %}
Unique key of the entity x assignment_id x admin_profile_id.
{% enddocs %}

{% docs base_deel_public__admin_profile_entities__fivetran_deleted %}
Boolean to indicate if this country_role_profile_unique_key has been deleted
{% enddocs %}

{% docs base_deel_public__admin_profile_entities__fivetran_synced %}
Last time the country_role_profile_unique_key record was synced to fivetran
{% enddocs %}

{% docs base_deel_public__admin_profile_entities__type %}
Type of entity assignment; GP or EOR.
{% enddocs %}

{% docs base_deel_public__admin_profile_entities__created_at %}
Timestamp when the entity assignment was created
{% enddocs %}

{% docs base_deel_public__admin_profile_entities__updated_at %}
Timestamp when the entity assignment was updated
{% enddocs %}

{% docs base_deel_public__admin_profile_entities__assignment_id %}
Unique ID of the assignment
{% enddocs %}