-- stg_data_observability__looker_model_explore_joins.sql

{{ config(
    materialized = 'view',
    schema = 'data_team',
    tags = ['hourly']
) }}

with final as (
    select

        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['model_name', 'explore_name', 'name', 'sql_on']) }} as pk,

        -- IDs
        foreign_key,
        sql_foreign_key,

        -- Strings
        model_name,
        explore_name,
        name as view_name,
        view_label,
        from_ as view_original_name,
        relationship,
        required_joins,
        sql_on,
        sql_table_name,
        type as join_type,

        -- Numerics

        -- Booleans
        outer_only as is_outer_only,

        -- Timestamps
        inserted_at,

        -- Semi-structured Data
        dependent_fields as dependent_fields,
        fields as filtered_fields


    from {{ source('data_observability', 'looker_model_explore_joins') }}
)

select *
from final
