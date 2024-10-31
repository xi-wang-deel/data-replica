/*
This macro is utilized to create the schema output for our dbt models.
In some cases, we leverage the default schema to concatenate with the schema we specify.
For the cases below, we have altered this to EXCLUDE the default dbt_ prefix:
    1) files that start with the stg_ prefix
    2) files that start with the base_gainsight prefix
    3) files in the transformation/intermediate directory
*/

{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- set default_schema = target.schema -%}

    {%- if custom_schema_name is none -%}
        {{ default_schema }}
    {%- elif 'transformation/staging' in node.path -%}
        stg_{{ custom_schema_name | trim }}
    {%- elif 'transformation/intermediate' in node.path -%}
        {{ custom_schema_name | trim }}
    {%- elif node.path[:19] == 'customer_analytics/' -%}
        {{ custom_schema_name | trim }}
    {%- elif 'analytics/marts' in node.path -%}
        {{ custom_schema_name | trim }}
    {%- elif node.path[:13] == 'data_science/' -%}
        {{ custom_schema_name | trim }}
    {%- elif node.path[:10] == 'reporting/' -%}
        rpt_{{ custom_schema_name | trim }}
    {%- elif node.resource_type == "seed" -%}
        {{ custom_schema_name | trim }}
    {%- else -%}
        {{ default_schema }}_{{ custom_schema_name | trim }}
    {%- endif -%}

{%- endmacro %}
