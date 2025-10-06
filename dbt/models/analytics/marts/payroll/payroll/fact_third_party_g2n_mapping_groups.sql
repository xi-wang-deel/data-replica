-- fact_third_party_g2n_mapping_groups.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['g.third_party_g2n_mapping_group_id','c.g2n_column_id']) }} as unique_key,
        g.third_party_id,
        g.icp_id,
        g.icp_name,
        g.legal_entity_id,
        g.third_party_g2n_mapping_group_id,
        g.g2n_mapping_group_name,
        g.mapping_scope as group_mapping_scope,
        g.state,
        g.reviewed_at as group_reviewed_at,
        g.created_at as group_created_at,
        g.updated_at as group_updated_at,
        c.g2n_column_id,
        c.category,
        c.sub_category,
        c.g2n_column_name,
        c.created_at as column_created_at,
        c.updated_at as column_updated_at
    from {{ ref('stg_deel_employment__third_party_g2n_mapping_groups') }} as g
        left join {{ ref('stg_deel_employment__third_party_g2n_mapping_columns') }} as c
            on g.third_party_g2n_mapping_group_id = c.third_party_g2n_mapping_group_id
)

select
    -- IDs
    unique_key,
    third_party_id,
    icp_id,
    third_party_g2n_mapping_group_id,
    g2n_column_id,
    legal_entity_id,

    -- Strings
    icp_name,
    g2n_mapping_group_name,
    group_mapping_scope,
    state,
    category,
    sub_category,
    g2n_column_name,

    -- Numerics


    -- Booleans


    -- Dates

    -- Timestamps
    group_reviewed_at,
    group_created_at,
    group_updated_at,
    column_created_at,
    column_updated_at

from final
