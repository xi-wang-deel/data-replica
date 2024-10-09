-- fivetran_destination_usage_monthly.sql

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['fivetran']
) }}

with final as (
    select
        -- IDs
        unique_key,

        -- Strings
        destination_id,
        destination_name,

        -- Numerics
        credits_spent,
        dollars_spent,
        active_rows_free_monthly,
        active_rows_paid_monthly,
        active_rows_total_monthly,
        credits_spent_per_million_mar,
        mar_per_credit_spent,
        amount_spent_per_million_mar,
        mar_per_amount_spent,

        -- Booleans

        -- Dates
        date_month

        -- Timestamp

        -- Semi-structured data

    from {{ ref('stg_fivetran_deel__usage_mar_destination_history') }}
)

select *
from final
