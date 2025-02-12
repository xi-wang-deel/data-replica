-- paid_channels_subregion_sqo_targets.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'marketing',
    tags = ['daily']
) }}

with regions as (
    select distinct
        sub_region,
        deel_region
    from {{ ref('stg_seeds_countries') }}
),

subregion_targets as (
    select * from {{ ref('stg_google_sheets_deel__paid_channels_subregion_sqo_targets') }}
),

final as (
    select
        st.*,
        r.deel_region
    from subregion_targets as st
        left join regions as r
            on st.subregion = r.sub_region
)

select * from final
