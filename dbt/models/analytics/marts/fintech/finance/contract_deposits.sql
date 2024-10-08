-- contract_deposits

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        contract_id,
        contract_oid,
        organization_id,
        -- Strings
        type,
        -- Numerics
        refund_amount_usd,
        refund_for_contract_termination_amount_usd,
        refund_before_contract_termination_amount_usd,
        deposit_standard_accrual_amount_usd,
        deposit_refund_repayment_amount_usd,
        deposit_standard_amount_usd,
        deposit_amount_usd,
        net_amount_usd,
        -- Booleans
        -- Dates
        -- Timestamps
        first_deposit_date,
        last_deposit_date,
        first_refund_date,
        last_refund_date,
        refund_for_contract_termination_from_date

    from {{ ref('int_contract_deposits') }}
)

select *
from final
