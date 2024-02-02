-- stg_deel_employment__global_ledger_reports.sql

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
        id as gp_gl_report_id,
        payroll_legal_entity_id,
        payroll_package_external_id,
        global_ledger_report_template_id as gp_gl_template_id,

        -- strings
        -- numerics
        -- booleans
        -- dates
        -- timestamps
        created_at,
        updated_at

        -- Semi-structured data


    from {{ source('deel_employment', 'global_ledger_reports') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_entity_id('payroll_legal_entity_id') }}
        and payroll_legal_entity_id not in ('70764', '86756', '85357', '84304', '84073', '79350', '73600', '68730', '62505', '95920', '96121', '44091', '55062')

)

select *
from final
