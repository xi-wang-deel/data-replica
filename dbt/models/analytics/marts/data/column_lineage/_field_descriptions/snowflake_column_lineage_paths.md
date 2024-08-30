

# Snowflake Column Lineage Paths

{% docs snowflake_column_lineage_paths__column_reference %}
Full table name of the table concatenated with column name
{% enddocs %}

{% docs snowflake_column_lineage_paths__node %}
Column identifier following the format {model_name}.{column_name}
{% enddocs %}

{% docs snowflake_column_lineage_paths__table_reference %}
Full table name of the table
{% enddocs %}

{% docs snowflake_column_lineage_paths__column_name %}
Raw column name
{% enddocs %}

{% docs snowflake_column_lineage_paths__paths %}
All possible lineages leading to the column. If there are multiple lineages, these are comma-separated.
{% enddocs %}

{% docs snowflake_column_lineage_paths__source_nodes %}
All of the "first" nodes, or raw source nodes, of each possible path to the column.
{% enddocs %}

{% docs snowflake_column_lineage_paths__sensitive_source_nodes %}
All of the sensitive "first" nodes, or raw source nodes, of each possible path to the column.
{% enddocs %}

{% docs snowflake_column_lineage_paths__is_sensitive %}
Boolean indicating if the columns contain sensitive data in its lineage.
{% enddocs %}
