-- dim_advance_user.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly', 'fintech']
) }}


with final as (
    select
        -- IDs
        contractor_id,
        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        min(iff(approved_advance_index = 1, created_at, null)) as first_approved_at,
        min(iff(paid_advance_index = 1, created_at, null)) as first_paid_at
    from {{ ref('int_deel_advances') }}
    group by 1
)

select *
from final
