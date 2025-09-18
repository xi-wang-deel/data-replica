-- stg_deel_mobility__immigration_wallets.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = 'immigration_wallet_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as immigration_wallet_id,
        immigration_document_requirement_id,
        document_type_id,
        document_name,
        latest_version_id,
        contract_oid,

        -- Strings

        -- Numerics
        version,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility_stream', 'immigration_wallets') }}
    where
        "_meta/op" != 'd'
)

select *
from final
