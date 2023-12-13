-- dbt_project_evaluator_warnings.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['weekly'],
) }}

-- fetching all the fact models that are using the dbt_project_evaluator source
{% set model_names = [] %}
{% for node in graph.nodes.values() %}
    {% if node.package_name == 'dbt_project_evaluator' and node.name.startswith('fct_') %}
        {% do model_names.append(node.name) %}
    {% endif %}
{% endfor %}

-- union all the counts of the fact models
with final as (
  {%- for source in model_names %}
    select count(*) as warning_count,
        '{{ source }}' as table_name
    from {{ source }} {% if not loop.last %} union all {% endif %}
  {% endfor %}
)

select * from final
