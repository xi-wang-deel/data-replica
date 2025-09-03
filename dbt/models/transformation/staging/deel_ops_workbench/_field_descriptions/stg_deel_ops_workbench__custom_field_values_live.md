# stg_deel_ops_workbench__custom_field_values_live

{% docs stg_deel_ops_workbench__custom_field_values_live__created_at %}
Timestamp from when the task configuration was created.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_values_live__updated_at %}
Timestamp from the last time the task configuration was updated.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_values_live___fivetran_synced %}
When the record was synced via Fivetran.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_values_live__custom_value_id %}
Primary key.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_values_live__custom_field_configuration_id %}
Reference to the Custom Field Configuration entity.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_values_live__task_id %}
Reference to the Task entity.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_values_live__custom_value %}
Value of custom field value. It combines in a single field the non-null value among value, amount_value, dropdown_multi_select_value and date_value.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_values_live__replacements %}
JSON object with the replacements for the redirect_to_url of the CustomFieldConfiguration.
{% enddocs %}