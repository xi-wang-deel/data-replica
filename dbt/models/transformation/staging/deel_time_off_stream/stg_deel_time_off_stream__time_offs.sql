-- stg_deel_time_off_stream__time_offs

{{
  config(
    materialized = 'view',
    schema = 'deel_time_off_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id::string as ID,
        id::string as time_off_id,

        -- IDs
        engage_id::string as engage_id,
        is_paid,
        time_off_type_id::string as time_off_type_id,
        recipient_profile_id::string as recipient_profile_id,
        requester_profile_id::string as requester_profile_id,
        contract_oid::string as contract_oid,
        external_integration_id::string as external_integration_id,
        contractor_time_off_id::string as contractor_time_off_id,
        organization_id::string as organization_id,
        uid::varchar as uid,
        eor_time_off_id::string as eor_time_off_id,
        time_off_event_id::string as time_off_event_id,
        original_employment_id::string as original_employment_id,

        -- Strings
        "_meta/op" as meta_op,
        deleted_by_type,
        other_type_description,
        external_integration_name,
        delete_reason,
        reason,
        description,
        deleted_by,
        status,

        -- Numerics
        time_off_percentage,
        deduction_amount,
        amount,

        -- Booleans
        is_retroactive,
        is_end_date_estimated,
        half_start_date,
        half_end_date,

        -- Dates
        start_date,
        end_date,
        requested_at,

        -- Timestamps

        -- Semi-structured data

        -- Other
        approved_at,
        registered_by_icp_at,
        created_at,
        canceled_at,
        updated_at,
        deleted_at,
        flow_published_at,
        plugin_status_processed_at

    from {{ source('deel_time_off_stream', 'time_offs_live') }}
    where "_meta/op" != 'd'
)

select *
from final
