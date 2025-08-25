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
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats_stream', 'feedback_forms') }}
    where "_meta/op" != 'd'
)

select *
from final
