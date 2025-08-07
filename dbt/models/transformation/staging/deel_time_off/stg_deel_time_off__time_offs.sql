-- stg_deel_time_off__time_offs.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as time_off_id,
        time_off_type_id,
        requester_profile_id,
        recipient_profile_id,
        contract_oid,
        uid,
        original_employment_id,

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
        requested_at,
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_time_off', 'time_offs') }}
    where _fivetran_deleted = false
)

select *
from final
