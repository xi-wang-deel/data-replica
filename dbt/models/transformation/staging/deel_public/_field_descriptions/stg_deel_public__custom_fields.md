# stg_deel_public__custom_fields

{% docs deel_public_custom_fields__custom_field_id %}
primary key id of the custom field
{% enddocs %}

{% docs deel_public_custom_fields__team_id %}
Related id to team table
{% enddocs %}

{% docs deel_public_custom_fields__organization_id %}
Related id to organization table
{% enddocs %}

{% docs deel_public_custom_fields__name %}
Name of the custom field
{% enddocs %}

{% docs deel_public_custom_fields__type %}
Type of custom field
{% enddocs %}

{% docs deel_public_custom_fields__possible_values %}
Possible values for list and multiselect custom fields
{% enddocs %}

{% docs deel_public_custom_fields__created_at %}
Timestamp that record was created
{% enddocs %}

{% docs deel_public_custom_fields__updated_at %}
Timestamp when record was last updated
{% enddocs %}

{% docs deel_public_custom_fields__deleted_at %}
Timestamp when record was deleted
{% enddocs %}

{% docs deel_public_custom_fields__default_value %}
Default value for the custom field
{% enddocs %}

{% docs deel_public_custom_fields__provided_by_client_or_worker %}
Specifies if the custom field is to be provided by client or worker
{% enddocs %}

{% docs deel_public_custom_fields__is_required %}
Specifies if the custom field is mandatory or not
{% enddocs %}

{% docs deel_public_custom_fields__is_enabled %}
Specifies if the custom field is enabled or not
{% enddocs %}

{% docs deel_public_custom_fields__is_sensitive %}
Specifies if the custom field contains sensitive information
{% enddocs %}

{% docs deel_public_custom_fields__only_for_worker_types %}
Specifies if the custom field is only meant for a specific type of workers
{% enddocs %}

{% docs deel_public_custom_fields__group_permission_set %}
Permissions set group that can view/edit this custom field
{% enddocs %}

{% docs deel_public_custom_fields__data_change_approval_policy_id %}
FK to approval_policies. Reference to the approval policy governing changes to values in this custom field
{% enddocs %}

{% docs deel_public_custom_fields__field_placement %}
To define the place where we will connect the value: contract or hris_profile
{% enddocs %}

{% docs deel_public_custom_fields__description %}
Description of the field (optional)
{% enddocs %}
