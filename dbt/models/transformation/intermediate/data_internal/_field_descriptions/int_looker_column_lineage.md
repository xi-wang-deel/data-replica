# int_looker_column_lineage

{% docs int_looker_column_lineage__aggregated_is_field_sensitive %}
This dimension indicates whether a field is considered sensitive, aggregated from various sources. It helps in identifying fields that require special handling or compliance measures.
{% enddocs %}

{% docs int_looker_column_lineage__aggregated_json_paths %}
This dimension contains aggregated JSON paths for the fields, which detail the lineage and transformations applied to the fields. It is used for tracing the data flow from source to Looker.
{% enddocs %}

{% docs int_looker_column_lineage__aggregated_json_source_nodes %}
This dimension includes aggregated JSON source nodes, representing the various nodes in the data lineage that contribute to the field. It provides a detailed view of the data lineage network.
{% enddocs %}

{% docs int_looker_column_lineage__aggregated_json_source_table %}
This dimension lists the aggregated source tables in JSON format from which the Looker fields are derived. It helps in understanding the original sources of the data.
{% enddocs %}

{% docs int_looker_column_lineage__aggregated_table_references %}
This dimension contains aggregated table references, showing the DBT table references that are associated with each Looker field. It links the Looker fields to their DBT models.
{% enddocs %}

{% docs int_looker_column_lineage__field_original_full_name %}
This dimension provides the full original name of the Looker field, including any prefixes or suffixes. It uniquely identifies each field within the Looker environment.
{% enddocs %}

{% docs int_looker_column_lineage__view_original_name %}
This dimension gives the original name of the Looker view to which the field belongs. It helps in grouping and organizing fields by their respective views.
{% enddocs %}

