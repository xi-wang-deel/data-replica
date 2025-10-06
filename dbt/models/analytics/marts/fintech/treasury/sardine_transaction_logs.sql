-- sardine_transaction_logs

{{
  config(
    materialized = 'view',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        sardine_transaction_id,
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
    from {{ ref('stg_deel_finwatch__sardine_transaction_logs') }}
)

select *
from final
