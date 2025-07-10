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
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at,
        _fivetran_synced,
        created_at,
        contract_end_date,

        -- Semi-structured data
        external_references

        -- Other

    from {{ source('deel_public', 'worker_termination_contracts') }}
    where _fivetran_deleted = false
)

select *
from final
