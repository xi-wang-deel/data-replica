-- stg_deel_time_off_stream__policies.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_time_off_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- IDs
        id::string as ID,
        id::string as policy_id,
        origin_policy_id::string as origin_policy_id,
        policy_type_id::string as policy_type_id,
        policy_origin_type::string as policy_origin_type,
        organization_id::string as organization_id,
        uid::varchar as uid,

        -- Strings
        "_meta/op" as meta_op,
        name,
        description,
        tracking_cadence,
        tracking_unit,

        -- Numerics
        tracking_unit_amount,
        max_time_off_per_tracking,

        -- Booleans
        can_team_manager_approve,
        can_direct_manager_approve,
        can_client_approve,
        enable_pay_out_balance,
        prorate_first_accrual,

        -- Dates
        tracking_start_date,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_time_off_stream', 'policies') }}
    where "_meta/op" != 'd'
)

select *
from final
