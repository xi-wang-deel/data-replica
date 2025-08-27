-- actuals_horseman_region_segment_daily.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'marketing',
    tags = ['daily']
) }}

with final as (
    select *
    from {{ ref('int_actuals_horseman_region_segment_daily') }}
    where qualifying_source_category != 'no_qualifying_source_category_attributed'
)

select * from final
