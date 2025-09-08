-- fact_auto_publish_errors.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with settings as (
    select *
    from {{ ref('stg_deel_public__auto_publish_settings') }}
),

runs as (
    select *
    from {{ ref('stg_deel_public__auto_publish_runs') }} 
),

final as (
select
        -- IDs
        r.auto_publish_run_id,
        s.payroll_event_id,
        s.legal_entity_id,
        
        -- Strings
        r.errors_list,
        -- Numerics

        -- Booleans

        -- Dates
        s.expected_auto_published_date,
        s.timezone as expected_auto_published_timezone,
        
        -- Timestamps
        s.timezone_scheduled_publish as scheduled_auto_published_at,
        r.run_at as actual_auto_published_at

    from settings s
    inner join runs r
        on r.auto_publish_settings_id = s.auto_publish_settings_id
)

select *
from final