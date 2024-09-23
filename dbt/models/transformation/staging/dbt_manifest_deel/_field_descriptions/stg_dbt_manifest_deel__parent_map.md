# stg_dbt_manifest_deel__parent_map

{% docs stg_dbt_manifest_deel__parent_map__unique_record_id %}
The unique identifier of a record in the table, created by concatenating node_id, parent_node_id, invocation_id
{% enddocs %}

{% docs stg_dbt_manifest_deel__parent_map__node_id %}
The unique identifier of the child node (model or resource)
{% enddocs %}

{% docs stg_dbt_manifest_deel__parent_map__parent_node_id %}
The unique identifier of the parent node (model or resource)
{% enddocs %}

{% docs stg_dbt_manifest_deel__parent_map__invocation_id %}
Foreign key linking to the manifest version metadata
{% enddocs %}
