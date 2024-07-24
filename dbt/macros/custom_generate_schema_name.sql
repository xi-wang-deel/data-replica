{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- set default_schema = target.schema -%}

    {%- if custom_schema_name is none -%}
        {{ default_schema }}
    {%- elif node.name | truncate(4, true, '') == 'stg_' -%}
        {{ log(node.name | truncate(4, true, '')) }}
        {{ custom_schema_name | trim }}
    {%- elif node.name | truncate(14, true, '') == 'base_gainsight' -%}
        {{ custom_schema_name | trim }}
    {%- elif node.name == 'int_golden_deel_history' -%}
        {{ custom_schema_name | trim }}
    {%- else -%}
        {{ default_schema }}_{{ custom_schema_name | trim }}
    {%- endif -%}

{%- endmacro %}
