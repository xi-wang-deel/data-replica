-- time_off_policies.sql

{{
  config(
    materialized = 'table',
    unique_key = '',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_time_off',
    tags = ['hourly']
  )
}}

with final as (
    select distinct
        {{ dbt_utils.surrogate_key(['p.policy_id', 'pwt.worker_type', 'pa.policy_country']) }} as time_off_policies_id,
        p.policy_id,
        p.policy_type_id,
        p.organization_id,
        p.name as policy_name,
        pt.name as policy_type,
        pa.policy_country,
        pwt.worker_type,
        tt.can_allow_half_day,
        tt.can_allow_unpaid_time_off,
        tt.requires_description as time_off_type_requires_description_for_time_off,
        tt.requires_attachment as requires_attachment_for_time_off,
        p.tracking_cadence,
        p.entitlement_start_type,
        p.balance_tracking_type,
        p.rollover_type,
        p.tracking_unit,
        p.entitlement_unit,
        p.entitlement_start_unit,
        p.rollover_expiration_unit,
        p.accrual_unit,
        p.rollover_limit_unit_amount,
        p.tracking_unit_amount,
        p.entitlement_unit_amount,
        p.entitlement_start_unit_amount,
        p.rollover_expiration_unit_amount,
        p.accrual_unit_amount,
        p.max_time_off_per_tracking,
        p.can_team_manager_approve,
        p.can_direct_manager_approve,
        p.can_client_approve,
        p.enable_pay_out_balance,
        p.enable_bank_holidays,
        p.zero_out_negative_balances_on_rollover,
        p.prorate_first_accrual,
        p.tracking_start_date,
        p.created_at as policy_created_at,
        p.updated_at as policy_updated_at
    from
        {{ ref('stg_deel_time_off__policies') }} as p
        left join {{ ref('stg_deel_time_off__policy_types') }} as pt
            on pt.policy_type_id = p.policy_type_id
        left join {{ ref('stg_deel_time_off__time_off_types') }} as tt
            on p.policy_id = tt.policy_id
        left join {{ ref('int_deel_time_off_policy_adopters') }} as pa
            on pa.policy_id = p.policy_id
        left join {{ ref('stg_deel_time_off__policy_worker_types') }} as pwt
            on pwt.policy_id = p.policy_id
)

select *
from final
