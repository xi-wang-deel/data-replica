{% macro join_snapshots(a, b) %}

{{ a }}.dbt_valid_from < ifNull({{ b }}.dbt_valid_to, current_timestamp())
and {{ b }}.dbt_valid_from < ifNull({{ a }}.dbt_valid_to, current_timestamp())

{% endmacro %}