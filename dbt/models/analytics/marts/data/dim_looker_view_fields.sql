-- dim_looker_view_fields.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with column_lineage_paths as (
    select *
    from {{ ref('int_snowflake_column_lineage_paths') }}
),

looker_lineage_paths as (
    select *
    from {{ ref('int_looker_column_lineage') }}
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
        --f.num_times_historically_used,
        coalesce(lower(scl.table_reference), lcl.aggregated_table_references::string) as dbt_table_reference,

        --Numerics
        f.usage_count_last_90_days,

        --Booleans
        f.is_field_hidden,
        f.is_field_primary_key,
        f.is_field_unused_last_90_days,
        coalesce(scl.is_sensitive, lcl.aggregated_is_field_sensitive) as dbt_is_field_sensitive,


        -- Dates

        -- Timestamps
        f.field_inserted_at,

        -- Semi-structured Data
        f.field_tags,
        coalesce(scl.paths, lcl.aggregated_json_paths) as dbt_field_paths,
        coalesce(scl.source_nodes, lcl.aggregated_json_source_nodes) as dbt_field_source_nodes,
        coalesce(scl.source_tables, lcl.aggregated_json_source_table) as dbt_field_source_table


    from
        fields as f
        left join column_lineage_paths as scl
            on
                f.snowflake_source_table = lower(scl.table_reference)
                and f.field_name = lower(scl.column_name)
        left join looker_lineage_paths as lcl
            on f.field_original_full_name = lcl.field_original_full_name
    {{ dbt_utils.group_by(n=29) }} --noqa
)

select
    {{ dbt_utils.generate_surrogate_key(['model_name', 'explore_name', 'view_name',
    'view_original_name', 'field_full_name']) }} as pk,
    *
from final
