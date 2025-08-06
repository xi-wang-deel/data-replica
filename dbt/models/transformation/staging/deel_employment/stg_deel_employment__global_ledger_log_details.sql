-- stg_deel_employment__global_ledger_log_details.sql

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
        id as global_ledger_log_details_id,
        global_ledger_log_id,


        -- strings
        reason,
        reasoning,
        global_ledger_template_snapshot,

        -- numerics
        -- booleans
        -- dates
        -- timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_employment', 'global_ledger_log_details') }}
    where
        _fivetran_deleted = false
)

select *
from final
