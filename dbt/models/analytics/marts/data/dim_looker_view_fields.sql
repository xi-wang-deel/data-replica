-- dim_looker_view_fields.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['daily']
) }}

with column_lineage_paths as (
    select *
    from {{ ref('int_snowflake_column_lineage_paths') }}
),

fields as (
    select *
    from {{ ref('int_looker_model_explores_views_fields') }}
),

final as (

    select

        -- Primary Key

        -- IDs


        -- Strings
        f.model_name,
        f.explore_name,
        f.view_name,
        f.view_original_name,
        f.field_category,
        f.field_type,
        f.field_full_name,
        f.field_name,
        f.field_original_full_name,
        f.field_description,
        f.field_full_label,
        f.field_short_label,
        f.macro_label_short,
        f.field_group_label,
        f.macro_field_group_label,
        f.field_sql,
        f.lookml_link,
        f.field_lookml_layer,
        f.num_times_historically_used,
        lower(cl.table_reference) as dbt_table_reference,

        --Numerics

        --Booleans
        f.is_field_hidden,
        f.is_field_primary_key,
        cl.is_sensitive as dbt_is_field_sensitive,


        -- Dates

        -- Timestamps
        f.field_inserted_at,

        -- Semi-structured Data
        f.field_tags,
        cl.paths as dbt_field_paths,
        cl.source_nodes as dbt_field_source_nodes,
        cl.source_tables as dbt_field_source_table


    from
        fields as f
        left join column_lineage_paths as cl
            on
                f.snowflake_source_table = lower(cl.table_reference)
                and f.field_name = lower(cl.column_name)
    {{ dbt_utils.group_by(n=28) }} --noqa
)

select
    {{ dbt_utils.generate_surrogate_key(['model_name', 'explore_name', 'view_name',
    'view_original_name', 'field_full_name']) }} as pk,
    *
from final
