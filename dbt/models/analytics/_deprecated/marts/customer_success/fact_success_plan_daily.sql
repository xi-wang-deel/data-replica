-- fact_success_plan_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['gainsight'],
    enabled = false
  )
}}

with success_plan_daily as (
    select *
    from {{ ref('int_success_plan_daily') }}
),

final as (
    select
        -- IDs
        unique_key,
        success_plan_id,
        organization_id,
        entity_id,
        sf_owner_id,

        -- Strings
        success_plan_type,
        owner_email,

        -- Booleans
        is_created,
        is_open,
        is_due,
        is_overdue,
        is_cancelled,
        is_closed,
        is_month_last_day_or_now,

        -- Dates
        date,
        due_date,
        created_date,
        closed_date,
        cancelled_date

    from success_plan_daily
)

select *
from final
