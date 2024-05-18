-- deel_time_tracking_new.sql

-- Refactor Notice:
-- This model, `deel_time_tracking_new`, is part of a refactoring effort. It temporarily
-- replaces the legacy `deel_time_tracking_new` model. Once it's confirmed that the
-- original model can be deprecated, we will remove the old model, update dependencies
-- accordingly, and rename this model by removing the '_new' suffix to maintain the 
-- standard naming convention. This step ensures minimal disruption and maintains
-- data integrity during the transition period.

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_time_tracking',
    tags = ['hourly']
  )
}}

with final as (
    select *
    from {{ ref('int_deel_time_tracking_new') }}
)

select *
from final
