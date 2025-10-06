-- stg_deel_employment__global_ledger_report_templates.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as gp_gl_template_id,
        payroll_legal_entity_id,

        -- strings
        consolidation_type,
        posting_date as posting_date_type,
        file_generation_format,
        category,
        name as gp_gl_template_name,

        -- numerics
        -- booleans
        -- dates
        -- timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        deleted_at::timestamp_ntz as deleted_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'global_ledger_report_templates') }}
    where
        "_meta/op" != 'd'
        and {{ filter_out_test_entity_id('payroll_legal_entity_id') }}
)

select *
from final
