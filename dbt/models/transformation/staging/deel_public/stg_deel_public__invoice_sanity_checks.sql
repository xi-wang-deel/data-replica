-- stg_deel_public__invoice_sanity_checks.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id::integer as sanity_check_id,

        -- Strings
        subset::string as subset,

        -- Numerics
        found_invoice_count::integer as found_invoice_count,
        compared_invoice_count::integer as compared_invoice_count,
        mismatch_count::integer as mismatch_count,

        -- Booleans
        -- Dates

        -- Timestamps
        ran_at::timestamp as ran_at,
        created_at_from::timestamp as created_at_from,
        created_at_to::timestamp as created_at_to,
        _fivetran_synced::timestamp as _fivetran_synced,

        -- Semi-structured data
        mismatch_data,
        missing_ids

    from {{ source('deel_public', 'invoice_sanity_checks') }}
    where _fivetran_deleted = false
)

select *
from final