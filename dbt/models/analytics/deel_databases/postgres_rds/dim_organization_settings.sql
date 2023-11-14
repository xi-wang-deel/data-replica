-- dim_organization_settings.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    unique_key = 'organization_settings_id',
    tags = ['hourly']
  )
}}

with final as (
    select *
    from {{ ref('stg_deel_public__organization_settings') }}
)

select * from final
