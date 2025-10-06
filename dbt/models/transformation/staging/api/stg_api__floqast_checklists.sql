-- stg_api__floqast_checklists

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
        id as floqast_checklist_id,
        entityid as entity_id,
        templateid as template_id,

        -- Strings
        description,
        period,
        _audit_created_by,
        signatures,
        tags,
        folder,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _audit_created_date

        -- Semi-structured data

        -- Other

    from {{ source('api', 'floqast_checklists') }}
)

select *
from final
