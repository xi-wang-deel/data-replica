-- stg_deel_public__worker_termination_contracts

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id,

        -- IDs
        termination_id,
        contract_oid,

        -- Strings
        status,

        -- Numerics

        -- Booleans
        cancelable,
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        contract_end_date::timestamp_tz as contract_end_date,

        -- Semi-structured data
        external_references

        -- Other

    from {{ source('deel_public_stream', 'worker_termination_contracts') }}
    where "_meta/op" != 'd'
)

select *
from final
