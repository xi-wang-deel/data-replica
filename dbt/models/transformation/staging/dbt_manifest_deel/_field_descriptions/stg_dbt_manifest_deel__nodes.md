# stg_dbt_manifest_deel__nodes

{% docs stg_dbt_manifest_deel__nodes__unique_id %}
Unique identifier for the node (unique_id from BaseNode)
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__invocation_id %}
Foreign key linking to the manifest version metadata.
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__node_file_path %}
The original path to the node file
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__name %}
Node name
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__resource_type %}
The type of resource (model, test, operation, etc.)
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__materialization_type %}
The type of materialization for the node, pulled from the config object (ie. table, view, incremental)
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__group_name %}
Group for the node
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__description %}
Description of the node
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__database %}
Database for the node
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__schema %}
Snowflake schema for the node
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__compiled_sql %}
The compiled SQL code
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__is_described %}
Boolean field showing if a model has a description present
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__created_at %}
Timestamp indicating when the node was created
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__tags %}
Tags associated with the node
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__sources %}
Sources the node depends on
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__config %}
Node configuration details (NodeConfig)
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__meta %}
Meta information associated with the node
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__columns %}
Column information associated with the node (ColumnInfo)
{% enddocs %}

{% docs stg_dbt_manifest_deel__nodes__depends_on %}
Node dependencies (depends_on object)
{% enddocs %}
