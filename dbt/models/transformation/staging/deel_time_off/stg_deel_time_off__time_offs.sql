-- stg_deel_time_off__time_offs.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as time_off_id,
        time_off_type_id::string as time_off_type_id,
        requester_profile_id::string as requester_profile_id,
        recipient_profile_id::string as recipient_profile_id,
        contract_oid::string as contract_oid,
        uid::varchar as uid,
        original_employment_id::string as original_employment_id,

        -- Strings
        description,
        other_type_description,
        reason,
        status,

        -- Numerics
        amount,
        time_off_percentage,

        -- Booleans
        is_paid,
        is_end_date_estimated,

        -- Dates
        start_date,
        end_date,
        half_start_date,
        half_end_date,
        registered_by_icp_at,

        -- Timestamps
        requested_at::timestamp_tz as requested_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_time_off_stream', 'time_offs') }}
    where "_meta/op" != 'd'
)

select *
from final
