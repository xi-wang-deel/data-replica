{% macro generate_column_yaml(column, model_yaml, column_desc_dict, parent_column_name="") %}
    {% if parent_column_name %}
        {% set column_name = parent_column_name ~ "." ~ column.name %}
    {% else %}
        {% set column_name = column.name %}
    {% endif %}

    {% do model_yaml.append('      - name: ' ~ column.name | lower ) %}
    {% do model_yaml.append('        description: "' ~ column_desc_dict.get(column.name | lower,'') ~ '"') %}
    {% do model_yaml.append('') %}

    {% if column.fields|length > 0 %}
        {% for child_column in column.fields %}
            {% set model_yaml = codegen.generate_column_yaml(child_column, model_yaml, column_desc_dict, parent_column_name=column_name) %}
        {% endfor %}
    {% endif %}
    {% do return(model_yaml) %}
{% endmacro %}

{% macro generate_model_yaml(model_name, upstream_descriptions=False, vertical=None) %}

{% set model_yaml=[] %}
{% set column_desc_dict =  codegen.build_dict_column_descriptions(model_name) if upstream_descriptions else {} %}

{% set verticals_dict = {
    "Platform & HR": "C05B5SLE8CX",
    "Connectivity & Fintech": "C05BE04PLTF",
    "Payroll": "C05BGTUMZ9Q",
    "EOR": "C05C6K760TA",
    "Contractors": "C05BA8N8F70",
    "GTM Analytics": "C05B2CB4THD",
    "GTM Tracking": "C05BNFY5JBW"
} %}

{% set vertical_id = verticals_dict.get(vertical, "Not found") %}

{% do model_yaml.append('\n') %}
{% do model_yaml.append('  - name: ' ~ model_name | lower) %}
{% do model_yaml.append('    description:  |
        Data Owner: First Last, ' ~ vertical ~ '
        Slack Channel ID: ' ~ vertical_id ~ '
        Dev Owner: N/A
        
        Table description 
') %}
{% do model_yaml.append('    columns:') %}

{% set relation=ref(model_name) %}
{%- set columns = adapter.get_columns_in_relation(relation) -%}

{% set id_columns = [] %}
{% set date_columns = [] %}
{% set other_columns = [] %}
{% set fivetran_columns = [] %}
{% for column in columns %}
    {% if column.name.lower().endswith('_id') or column.name.lower().endswith('id')%}
        {% do id_columns.append(column) %}
    {% elif column.name.lower().endswith('_date') or column.name.lower().endswith('_at') %}
        {% do date_columns.append(column) %}
    {% elif column.name.lower().startswith('_') %}
        {% do fivetran_columns.append(column) %}
    {% else %}
        {% do other_columns.append(column) %}
    {% endif %}
{% endfor %}

{% set id_columns = id_columns | sort(attribute='name') %}
{% set date_columns = date_columns | sort(attribute='name') %}
{% set other_columns = other_columns | sort(attribute='name') %}
{% set fivetran_columns = fivetran_columns | sort(attribute='name') %}

{% set updated_columns = id_columns + other_columns + date_columns + fivetran_columns %}

{% for column in updated_columns %}
    {% set model_yaml = codegen.generate_column_yaml(column, model_yaml, column_desc_dict) %}
{% endfor %}

{% if execute %}

    {% set joined = model_yaml | join ('\n') %}
    {{ log(joined, info=True) }}
    {% do return(joined) %}

{% endif %}

{% endmacro %}
