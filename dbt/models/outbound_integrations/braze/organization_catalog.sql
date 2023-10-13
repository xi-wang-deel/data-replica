-- organization_catalog.sql
{{
    config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'braze_cloud_ingestion',
    tags = ['daily']
    )
}}

{%- set ref_table = 'fact_braze_organizations' -%}
{%-
    set all_columns = adapter.get_columns_in_relation(
    ref(ref_table)
        )
-%}

{%- set non_property_cols = ["organization_id", "properties_key", "updated_at"] -%}


select
    updated_at,
    organization_id::varchar as id, -- id column in braze must be a varchar
    object_construct(
        {%- for col in all_columns if col.column.lower() not in non_property_cols %}
            '{{ col.column.lower() }}', {{ col.column.lower() }}{%- if not loop.last -%} , {%- endif -%}
        {%- endfor %}
     ) as payload
from {{ ref(ref_table) }}
