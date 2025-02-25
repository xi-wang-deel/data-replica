-- stg_deel_ats__feedback_forms

{{
  config(
    materialized = 'view',
    schema = 'deel_ats',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as feedback_forms_id,

        -- IDs
        form_builder_form_id,
        organization_id,
        form_builder_form_revision_id,

        -- Strings
        status_enum,
        richtext_description,
        title,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at,
        created_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats', 'feedback_forms') }}
    where _fivetran_deleted = false
)

select *
from final
