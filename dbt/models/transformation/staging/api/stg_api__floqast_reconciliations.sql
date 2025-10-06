-- stg_api__floqast_reconciliations

{{
  config(
    materialized = 'view',
    schema = 'api',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        templateid as template_id,
        _id as floqast_reconciliation_id,

        -- Strings
        currency,
        period,
        tags,
        accounts,
        type,
        folder,
        gl,
        name,
        glbalance,

        signatures,
        entity,
        journalsource,
        _audit_created_by,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updatedat as updated_at,
        _audit_created_date

        -- Semi-structured data

        -- Other

    from {{ source('api', 'floqast_reconciliations') }}
)

select *
from final
