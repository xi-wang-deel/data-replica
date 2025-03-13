-- stg_deel_expense_cards__employee_budget_history

{{
  config(
    materialized = 'view',
    schema = 'deel_expense_cards',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        employee_id,
        id as employee_budget_history_id,

        -- Strings
        amount_currency,
        budget_month,
        status,
        old_balance_currency,
        failure_reason,

        -- Numerics
        amount,
        max_monthly_budget,
        old_balance,

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced,
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('cards_expense_cards', 'employee_budget_history') }}
    where _fivetran_deleted = false
)

select *
from final
