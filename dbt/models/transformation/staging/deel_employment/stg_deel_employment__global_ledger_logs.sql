-- stg_deel_employment__global_ledger_logs.sql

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
        id as global_ledger_log_id,
        payroll_legal_entity_id,
        payroll_settings_id,
        global_ledger_report_template_id,

        -- strings
        type,
        run_mode,
        source,
        status,

        -- numerics
        -- booleans
        -- dates
        -- timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_employment', 'global_ledger_logs') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_entity_id('payroll_legal_entity_id') }}
)

select *
from final
