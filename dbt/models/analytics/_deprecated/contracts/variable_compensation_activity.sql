-- variable_compensation_activity.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['hourly'],
    enabled = False
  )
}}

with final as (
    select

    -- IDs
    unique_key,
    variable_compensation_id,
    contract_id,

    -- Strings
    title,
    type,
    attachment_key,
    contract_type,
    frequency,
    compensation_amount,

    -- Numerics

    -- Booleans

    -- Timestamps
    date,
    created_at,
    effective_date,
    activated_at,
    deactivated_at

from {{ ref('int_variable_compensation_activity') }}
)

select *
from final
