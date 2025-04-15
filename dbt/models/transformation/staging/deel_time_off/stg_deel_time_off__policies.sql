-- stg_deel_time_off__policies.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as policy_id,
        origin_policy_id,
        policy_type_id,
        policy_origin_type,
        organization_id,
        uid,

        -- Strings
        name,
        description,
        tracking_cadence,
        entitlement_start_type,
        balance_tracking_type,
        rollover_type,
        tracking_unit,
        entitlement_unit,
        entitlement_start_unit,
        rollover_expiration_unit,
        accrual_unit,
        accrual_type,

        -- Numerics
        rollover_limit_unit_amount,
        tracking_unit_amount,
        entitlement_unit_amount,
        entitlement_start_unit_amount,
        rollover_expiration_unit_amount,
        accrual_unit_amount,
        max_time_off_per_tracking,

        -- Booleans
        can_team_manager_approve,
        can_direct_manager_approve,
        can_client_approve,
        enable_pay_out_balance,
        enable_bank_holidays,
        zero_out_negative_balances_on_rollover,
        prorate_first_accrual,

        -- Dates
        tracking_start_date,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_time_off', 'policies') }}
    where _fivetran_deleted = false
)

select *
from final
