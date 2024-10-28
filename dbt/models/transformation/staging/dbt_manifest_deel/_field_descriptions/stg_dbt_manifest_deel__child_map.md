# stg_dbt_manifest_deel__child_map

{% docs stg_dbt_manifest_deel__child_map__unique_record_id %}
The unique identifier of a record in the table, created by concatenating node_id, child_node_id, invocation_id
{% enddocs %}

{% docs stg_dbt_manifest_deel__child_map__node_id %}
The identifier of the node (model or resource) in the dbt manifest
{% enddocs %}

{% docs stg_dbt_manifest_deel__child_map__child_node_id %}
The identifier of a child node (tests, models, etc.) related to the parent node
{% enddocs %}

{% docs stg_dbt_manifest_deel__child_map__invocation_id %}
Foreign key linking to the manifest version metadata
{% enddocs %}

{% docs stg_dbt_manifest_deel__child_map__node_resource_type %}
Type of node, extracted from first part of node_id (split using ".")
{% enddocs %}

{% docs stg_dbt_manifest_deel__child_map__child_node_resource_type %}
Type of child node, extracted from first part of child_node_id (split using ".")
{% enddocs %}

{% docs stg_dbt_manifest_deel__child_map__child_name_name %}
Name associated with the child name, extracted from id value (split using ".")
{% enddocs %}