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
{% set schema = 'dbt' %}
{% set database = target.database %}

with union_cte as ( -- noqa: PRS
  {% for model in model_names %}
    select '{{ model }}' as table_name
    from {{ database }}.{{ schema }}.{{ model }} {% if not loop.last %} union all {% endif %}
  {% endfor %}
),

final as (
    select
        table_name,
        count(*) as warning_count
    from union_cte
    group by table_name
)

select * from final
