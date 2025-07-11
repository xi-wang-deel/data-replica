-- treasury_funding_tasks

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    unique_key = 'funding_tasks_id',
    tags = ['quicksync']
  )
}}

with final as (
    select
        -- IDs
        ft.funding_tasks_id,
        ft.financial_account_id,
        ft.transfer_id,
        ft.deel_legal_entity_id,
        ft.payout_package_id,

        -- Strings
        fa.name as financial_account_name,
        pp.legal_entity_name,
        pp.payment_type,
        ft.country_code,
        ft.funding_status,
        ft.funding_type,
        ft.payout_type,
        ft.product,

        -- Numerics
        ft.amount_total,
        ft.amount_paid,
        ft.external_funded_amount,
        ft.funding_amount,
        ft.buffer_percent,
        ft.funded_amount,
        ft.previous_month_salaries_total,
        ft.previous_month_liabilities_total,

        -- Booleans
        ft.mark_as_funded,

        -- Dates

        -- Timestamps
        ft.cycle_at,
        ft.due_at,
        ft.payout_executing_at,
        ft.external_funded_at,
        ft.created_at,
        ft.updated_at

        -- Semi-structured data

    from
        {{ ref('stg_deel_treasury__funding_tasks') }} as ft
        left join {{ ref('int_treasury_account') }} as fa
            on ft.financial_account_id = fa.financial_account_id
        left join {{ ref('stg_deel_payments__payment_packages') }} as pp
            on pp.client_ref::varchar = ft.payout_package_id::varchar
)

select * from final
