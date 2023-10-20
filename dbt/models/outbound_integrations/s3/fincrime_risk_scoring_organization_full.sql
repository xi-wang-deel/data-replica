-- fincrime_risk_scoring_organization_full.sql

{{
    config(
    materialized = 'table',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_unload',
    tags = ['s3_unload_daily']
    )
}}

{%- set ref_table = 'fincrime_risk_scoring_organization' -%}
{%-
    set all_columns = adapter.get_columns_in_relation(
    ref(ref_table)
        )
-%}

{%- set score_cols = [] -%}

{%- for col in all_columns -%}
    {%- if col.column.lower().startswith('score_') -%}
        {{ score_cols.append(col.column.lower()) or "" }}
    {%- endif -%}
{%- endfor -%}

select 
    {%- for col in all_columns if col.column.lower() not in score_cols %}
        {{ col.column | lower }},
    {%- endfor %}
    object_construct(
        {%- for col in score_cols %}
            '{{ col }}', {{ col }}{%- if not loop.last -%} , {%- endif -%}
        {%- endfor %}
    ) as scores
from {{ ref(ref_table) }}
