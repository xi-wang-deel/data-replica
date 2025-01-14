-- stg_deel_finwatch__sardine_transaction_logs

{{
  config(
    materialized = 'view',
    schema = 'deel_finwatch',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as sardine_transaction_id,
        transaction_id,

        -- Strings
        session_key,
        task_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        _fivetran_synced,
        created_at,

        -- Semi-structured data
        payload

        -- Other

    from {{ source('deel_finwatch', 'sardine_transaction_logs') }}
    where _fivetran_deleted = false
)

select *
from final
