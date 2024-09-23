# stg_dbt_manifest_deel__groups

{% docs stg_dbt_manifest_deel__groups__group_id %}
The unique identifier for the group
{% enddocs %}

{% docs stg_dbt_manifest_deel__groups__invocation_id %}
Foreign key linking to the manifest version metadata
{% enddocs %}

{% docs stg_dbt_manifest_deel__groups__group_name %}
The name of the group
{% enddocs %}

{% docs stg_dbt_manifest_deel__groups__slack_group_id %}
The slack group assigned to the group['owner'] object
{% enddocs %}

{% docs stg_dbt_manifest_deel__groups__resource_type %}
The type of resource (e.g., group)
{% enddocs %}

{% docs stg_dbt_manifest_deel__groups__groups_file_path %}
The original file path where the group was defined
{% enddocs %}

{% docs stg_dbt_manifest_deel__groups__owner %}
The owner of the group, typically a dictionary with name and email
{% enddocs %}
