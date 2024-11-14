# int_dbt_executions_enriched

{% docs int_dbt_executions_enriched__unique_key %}
Unique identifier for a row, this is created by combining invocation_id, node_id, and parent_node_id
{% enddocs %}

{% docs int_dbt_executions_enriched__model %}
The model value represents the node or parent node of a test executed during an invocation
{% enddocs %}

{% docs int_dbt_executions_enriched__database %}
The database from the node executed, or extracted from the parent node
{% enddocs %}

{% docs int_dbt_executions_enriched__schema %}
The schema from the node executed, or extracted from the parent node
{% enddocs %}

{% docs int_dbt_executions_enriched__group_name %}
The group name from the node executed, or extracted from the parent node
{% enddocs %}

{% docs int_dbt_executions_enriched__is_model_success %}
Returns TRUE if a model and its child tests have statuses of either 'success', 'pass', or 'warn'
{% enddocs %}

{% docs int_dbt_executions_enriched__is_invocation_success %}
Returns TRUE if all models and tests within an invocation have a status of 'success', 'pass', or 'warn'
{% enddocs %}

{% docs int_dbt_executions_enriched__has_failing_tests %}
Returns TRUE if a model has a child tests with a status of 'fail'
{% enddocs %}
