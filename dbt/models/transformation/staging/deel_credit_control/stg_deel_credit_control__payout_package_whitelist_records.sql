-- stg_deel_credit_control__payout_package_whitelist_records

{{
  config(
    materialized = 'view',
    schema = 'deel_credit_control',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as payout_package_whitelist_record_id,

        -- IDs
        whitelisted_by_user_id,
        ops_ticket_id,
        organization_id,

        -- Strings
        payout_package_reference,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_credit_control_stream', 'payout_package_whitelist_records') }}
    where "_meta/op" != 'd'
)

select *
from final
