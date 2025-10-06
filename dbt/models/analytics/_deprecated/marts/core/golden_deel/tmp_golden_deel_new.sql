-- tmp_golden_deel_new.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    unique_key = 'organization_id',
    tags = ['hourly', 'product'],
    enabled = false
) }}


with final as (
    select *
    from {{ ref('int_tmp_golden_deel_new') }}
)

select * from final
