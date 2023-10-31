-- stg_deel_employment__global_ledger_reports.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
  )
}}

with final as (
    select
        -- IDs
        id as global_general_ledger_report_id,
        payroll_legal_entity_id,
        payroll_package_external_id,
        global_ledger_report_template_id as global_general_ledger_report_template_id,

        -- strings
        -- numerics
        -- booleans
        -- dates
        -- timestamps
        created_at,
        updated_at

        -- Semi-structured data


    from {{ source('deel_employment', 'global_ledger_reports') }}
    where _fivetran_deleted = false
)

select *
from final
