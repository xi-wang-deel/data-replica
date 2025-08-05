-- dim_eor_contract_copyright_tax_relief_documents.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ['hourly', 'eor']
) }}

with final as (
    select
        -- Primary Key
        docs.eor_contract_copyright_tax_relief_document_id,

        -- IDs
        tr.eor_contract_id,
        docs.eor_contract_copyright_tax_relief_id,
        docs.form_builder_submission_id,

        -- Strings
        docs.rejection_reason,
        docs.submission_year_month,
        docs.submission_status,

        -- Numerics
        docs.tax_percentage,

        -- Timestamps
        docs.submitted_at,
        docs.updated_at,
        docs.submission_deadline_date,
        docs.reviewed_at,
        docs.created_at

    from {{ ref('stg_deel_eor_experience__eor_contract_copyright_tax_relief_documents') }} as docs
        left join {{ ref('stg_deel_eor_experience__eor_contract_copyright_tax_reliefs') }} as tr
            on docs.eor_contract_copyright_tax_relief_id = tr.eor_contract_copyright_tax_relief_id
)

select *
from final
