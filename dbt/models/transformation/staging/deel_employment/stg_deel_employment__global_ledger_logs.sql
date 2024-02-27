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

        -- strings
        type,

        -- numerics
        -- booleans
        -- dates
        -- timestamps
        created_at

        -- Semi-structured data

    from {{ source('deel_employment', 'global_ledger_logs') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_entity_id('payroll_legal_entity_id') }}
)

select *
from final
