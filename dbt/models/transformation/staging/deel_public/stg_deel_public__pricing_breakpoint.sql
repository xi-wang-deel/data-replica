-- stg_deel_public__pricing_breakpoint.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id::int as pricing_breakpoint_id,
        pricing_id::int as pricing_id,

        -- Strings
        sequence::varchar as breakpoint_sequence,
        contracts_count::varchar as contracts_count,

        -- Numerics
        coalesce(fee_starter, fee) as fee_starter,
        coalesce(fee_leaver, fee) as fee_leaver,
        fee as platform_fee,

        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi structured data

    from {{ source('deel_public', 'pricing_breakpoint') }}
    where _fivetran_deleted = false

)

select *
from final
