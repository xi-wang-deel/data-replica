-- stg_deel_employment__payout_request_changelogs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id::text as payout_request_changelogs_id,
        payout_request_id::text as payout_request_id,
        user_id::text as user_id,

        -- Strings
        action::text as action,
        message::text as message,
        user_name::text as user_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        deleted_at::timestamp_ntz as deleted_at

        -- Semi-structured data

    from {{ source('deel_employment', 'payout_request_changelogs') }}
    where _fivetran_deleted = false
)

select *
from final
