# stg_dbt_manifest_deel__group_map

{% docs stg_dbt_manifest_deel__group_map__unique_record_id %}
The unique identifier of a record in the table, created by concatenating node_id, invocation_id
{% enddocs %}

{% docs stg_dbt_manifest_deel__group_map__group_id %}
The name of the group associated with the node
{% enddocs %}

{% docs stg_dbt_manifest_deel__group_map__node_id %}
A unique node_id value that belongs to this group
{% enddocs %}

{% docs stg_dbt_manifest_deel__group_map__invocation_id %}
Foreign key linking to the manifest version metadata
{% enddocs %}
