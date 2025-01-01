-- horseman_subregion_sqo_targets.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'marketing',
    tags = ['daily']
) }}

with final as (
    select * from {{ ref('int_targets_horseman_region_segment_daily') }}
)

select * from final
