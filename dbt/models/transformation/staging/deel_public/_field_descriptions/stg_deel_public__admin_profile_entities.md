# stg_deel_public__admin_profile_entities

{% docs stg_deel_public__admin_profile_entities__admin_profile_id %}
Unique identifier of admin profile that is assigned to the entity
{% enddocs %}

{% docs stg_deel_public__admin_profile_entities__entity_assignment_id %}
Unique key of the model
{% enddocs %}

{% docs stg_deel_public__admin_profile_entities__legal_entity_id %}
Unique ID of the legal entity that is linked to the assignment
{% enddocs %}

{% docs stg_deel_public__admin_profile_entities__entity_assignment_type %}
Type of entity assignment; GP or EOR.
{% enddocs %}

{% docs stg_deel_public__admin_profile_entities__created_at %}
Timestamp when the entity assignment was created
{% enddocs %}

{% docs stg_deel_public__admin_profile_entities__updated_at %}
Timestamp when the entity assignment was updated
{% enddocs %}

{% docs stg_deel_public__admin_profile_entities__entity_role_profile_order_desc %}
Descending order of records for each entity x assignment_id x admin_profile_id combination. Record 1 is the most recent one.
{% enddocs %}

{% docs stg_deel_public__admin_profile_entities__valid_from %}
Timestamp when the record was active from.
{% enddocs %}

{% docs stg_deel_public__admin_profile_entities__valid_to %}
Timestamp when the record was active until.
{% enddocs %}

{% docs stg_deel_public__admin_profile_entities__is_entity_profile_assignment_active %}
Boolean to indicate if the profile assignment is active at this time
{% enddocs %}
