-- stg_deel_time_off__policies.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as policy_id,
        origin_policy_id::string as origin_policy_id,
        policy_type_id::string as policy_type_id,
        policy_origin_type::string as policy_origin_type,
        organization_id::string as organization_id,
        uid::string as uid,

        -- Strings
        name,
        description,
        tracking_cadence,
        null as entitlement_start_type,
        null as balance_tracking_type,
        null as rollover_type,
        tracking_unit,
        null as entitlement_unit,
        null as entitlement_start_unit,
        null as rollover_expiration_unit,
        null as accrual_unit,
        null as accrual_type,

        -- Numerics
        null as rollover_limit_unit_amount,
        tracking_unit_amount,
        null as entitlement_unit_amount,
        null as entitlement_start_unit_amount,
        null as rollover_expiration_unit_amount,
        null as accrual_unit_amount,
        max_time_off_per_tracking,

        -- Booleans
        can_team_manager_approve,
        can_direct_manager_approve,
        can_client_approve,
        enable_pay_out_balance,
        null as enable_bank_holidays,
        null as zero_out_negative_balances_on_rollover,
        prorate_first_accrual,

        -- Dates
        tracking_start_date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_time_off_stream', 'policies') }}
    where "_meta/op" != 'd'
)

select *
from final
