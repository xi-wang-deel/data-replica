-- stg_roots_engage_ninja__pto_request.sql

{{ config(
    materialized = 'view',
    schema = 'roots_engage_ninja',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as engage_ninja_pto_request_id,
        original_approver_id,
        approver_id,
        uuid,
        profile_id,
        ooo_type_id,


        -- Strings
        status,
        message as leave_reason,


        -- Numerics

        -- Booleans
        modified as is_modified,
        retroactive as is_retroactive,
        muted as is_muted,

        -- Dates
        returned_early_on as returned_early_on_date,
        start_date,
        end_date,

        -- Timestamps
        last_modified as modified_at,
        _end_time as end_time,
        _start_time as start_time,
        status_updated_at,
        created_at,
        _fivetran_synced
    from {{ source('engage_ninja', 'ninja_ptorequest') }}
    where _fivetran_deleted = false
)

select *
from final
