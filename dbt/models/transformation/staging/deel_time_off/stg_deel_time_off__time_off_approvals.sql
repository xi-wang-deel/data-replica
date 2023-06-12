-- stg_deel_time_off__time_off_approvals.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as time_off_approval_id,
        time_off_id,
        reviewer_profile_id,
        approval_rule_id,
        uid,

        -- Strings
        status as approval_status,
        comment,

        -- Numerics

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_time_off', 'time_off_approvals') }}
    where _fivetran_deleted = false

)

select *
from final
