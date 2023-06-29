-- stg_sorted_public__tax_registration.sql

{{
  config(
    materialized = 'view',
    schema = 'sorted_public',
    tags = ['sorted', 'hourly']
  )
}}

with final as (
    select

        -- IDs
        tr.id as tax_registration_id,
        tr.confirmation_document_id,
        tr.business_id,

        -- Strings
        object_keys(tr.data) [0]::string as tax_registration_country,

        -- Numerics

        -- Booleans
        tr.sent_with_sorted,
        tr.started_submission_process,
        tr.is_correction,

        -- Dates
        tr.approval_receive_date,

        -- Timestamps
        tr.reported_date,
        tr.created_at,
        tr.updated_at,

        -- Semi-structured data
        tr.pages_validity,
        tr.data

    from {{ source('sorted_public', 'taxregistration') }} as tr
)

select *
from final
