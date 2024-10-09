-- stg_fivetran_deel__usage_mar_destination_history.sql

{{
  config(
    materialized = 'view',
    schema = 'fivetran_deel',
    tags = ['fivetran']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['destination_id' , 'measured_month', 'destination_name']) }} as unique_key,

        -- Strings
        destination_id,
        destination_name,

        -- Numerics
        credits_spent,
        dollars_spent,
        free_monthly_active_rows as active_rows_free_monthly,
        paid_monthly_active_rows as active_rows_paid_monthly,
        total_monthly_active_rows as active_rows_total_monthly,
        credits_spent_per_million_mar,
        mar_per_credit_spent,
        amount_spent_per_million_mar,
        mar_per_amount_spent,

        -- Booleans

        -- Dates
        measured_month as date_month

        -- Timestamp

        -- Semi-structured data

    from {{ source('fivetran_log_fivetran_platform', 'fivetran_platform__usage_mar_destination_history') }}
)

select *
from final
