-- stg_deel_hr__modification_reasons

{{
  config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as modification_reason_id,

        -- IDs
        oid as modification_reason_oid,
        organization_id,

        -- Strings
        description as modification_reason_description,
        reason as modification_reason,

        -- Numerics
        modified_by,

        -- Booleans

        -- Dates

        -- Timestamps
        modified_at,
        deleted_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'modification_reasons') }}
    where _fivetran_deleted = false
)

select *
from final
