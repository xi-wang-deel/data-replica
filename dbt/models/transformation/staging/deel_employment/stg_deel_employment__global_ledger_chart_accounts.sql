-- stg_deel_employment__global_ledger_chart_accounts.sql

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
        id as gp_gl_chart_account_id,
        payroll_legal_entity_id,

        -- strings
        account_code,
        account_name

        -- numerics
        -- booleans
        -- dates
        -- timestamps

        -- Semi-structured data

    from {{ source('deel_employment', 'global_ledger_chart_accounts') }}
    where
        not _fivetran_deleted
        and {{ filter_out_test_entity_id('payroll_legal_entity_id') }}
        and payroll_legal_entity_id not in ('70764', '86756', '85357', '84304', '84073', '79350', '73600', '68730', '62505', '95920', '96121', '44091', '55062')
)

select *
from final
