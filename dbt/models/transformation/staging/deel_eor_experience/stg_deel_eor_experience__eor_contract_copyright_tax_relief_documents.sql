-- stg_deel_eor_experience__eor_contract_copyright_tax_relief_documents

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as eor_contract_copyright_tax_relief_document_id,

        -- IDs
        eor_contract_copyright_tax_relief_id,
        form_builder_submission_id,

        -- Strings
        rejection_reason,
        submission_year_month,
        submission_status,

        -- Numerics
        tax_percentage,

        -- Booleans

        -- Dates

        -- Timestamps
        submitted_at::timestamp_tz as submitted_at,
        updated_at::timestamp_tz as updated_at,
        submission_deadline_date::timestamp_tz as submission_deadline_date,
        reviewed_at::timestamp_tz as reviewed_at,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_eor_experience_stream', 'eor_contract_copyright_tax_relief_documents') }}
    where "_meta/op" != 'd'
)

select *
from final
