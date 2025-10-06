-- stg_deel_employment__global_ledger_log_details.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['daily']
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
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'global_ledger_log_details') }}
    where
        "_meta/op" != 'd'
)

select *
from final
