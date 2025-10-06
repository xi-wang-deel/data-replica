-- stg_deel_time_off__time_off_approvals.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as time_off_approval_id,
        time_off_id::string as time_off_id,
        reviewer_profile_id::string as reviewer_profile_id,
        approval_rule_id::string as approval_rule_id,
        uid::varchar as uid,

        -- Strings
        status as approval_status,
        comment,

        -- Numerics

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_time_off_stream', 'time_off_approvals') }}
    where "_meta/op" != 'd'

)

select *
from final
