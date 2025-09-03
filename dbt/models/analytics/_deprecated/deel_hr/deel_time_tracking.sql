-- deel_time_tracking.sql

-- Deprecation Notice:
-- This is the original `deel_time_tracking` model currently under review for deprecation.
-- As part of our refactoring process, this model has been temporarily replaced by
-- `deel_time_tracking_new`. Once we validate that all functionalities and dependencies
-- have been seamlessly transitioned to the new model, this legacy model will be deprecated.
-- Further updates and the final deprecation notice will follow once approvals are secured.

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['hourly'],
    enabled = false
  )
}}

with final as (
    select *
    from {{ ref('int_deel_time_tracking') }}
)

select *
from final
