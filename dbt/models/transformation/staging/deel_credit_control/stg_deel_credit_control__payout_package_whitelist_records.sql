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
        _fivetran_synced,
        updated_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_credit_control', 'payout_package_whitelist_records') }}
    where _fivetran_deleted = false
)

select *
from final
