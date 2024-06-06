

# Snowflake Column Lineage Edgelist

{% docs snowflake_column_lineage_edgelist__source %}
Source column that is a dependency of the target column. Follows the format {model_name}.{column_name}
{% enddocs %}

{% docs snowflake_column_lineage_edgelist__target %}
Target column that depends on the source column. Follows the format {model_name}.{column_name}
{% enddocs %}

{% docs snowflake_column_lineage_edgelist__source_table_reference %}
Full table name of the source table
{% enddocs %}

{% docs snowflake_column_lineage_edgelist__source_column %}
Raw source column name
{% enddocs %}

{% docs snowflake_column_lineage_edgelist__target_table_reference %}
Full table name of the target table
{% enddocs %}

{% docs snowflake_column_lineage_edgelist__target_column %}
Raw target column name
{% enddocs %}

{% docs snowflake_column_lineage_edgelist__is_sensitive %}
Boolean indicating if the columns contain sensitive data (based on source column, but applies to target column also)
{% enddocs %}
