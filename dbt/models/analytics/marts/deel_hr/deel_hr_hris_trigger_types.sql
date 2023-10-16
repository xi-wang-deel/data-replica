-- hris_trigger_types

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_public',
    tags = ['deel_public', 'hourly']
    )
}}

with final as (
    select *
    from
        {{ ref('stg_deel_public__hris_trigger_types') }}
)

select * from final
