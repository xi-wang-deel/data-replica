-- stg_deel_time_tracking_stream__contracts

{{
  config(
    materialized = 'view',
    schema = 'deel_time_tracking_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as time_tracking_contract_id,

        -- IDs
        submission_method_id,
        rate_policy_id,
        contract_id as contract_oid,
        icp_id,
        schedule_id,
        employee_contract_id,
        legal_entity_id,

        -- Strings
        country,
        "_meta/op" as meta_op,
        flsa_overtime_status,
        overtime_acknowledgement,
        contract_type,

        -- Numerics
        hourly_rate as contract_hourly_rate,

        -- Booleans
        is_embedded_payroll,
        is_hourly,

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        created_at,
        updated_at,
        flow_published_at

    from {{ source('deel_time_tracking_stream', 'contracts_live') }}
    where "_meta/op" != 'd'
)

select *
from final
