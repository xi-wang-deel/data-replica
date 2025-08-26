-- stg_deel_credit_control__credit_control_actions

{{
  config(
    materialized = 'view',
    schema = 'deel_credit_control',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as action_id,
        organization_id,
        -- Strings
        version,

        -- Numerics
        -- Booleans
        has_blocked_withdrawals_from_balance,
        is_written_off,
        is_eor_contract_onboarding_blocked,
        is_increasing_eor_spending_blocked,
        is_gp_deposit_refunds_blocked,
        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
        -- Semi-structured data
    from
        {{ source('deel_credit_control_stream', 'credit_control_actions') }}
    where
        "_meta/op" != 'd'
)

select *
from final
