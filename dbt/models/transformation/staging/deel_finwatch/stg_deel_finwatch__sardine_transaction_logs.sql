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
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,

        -- Semi-structured data
        parse_json(payload::varchar) as payload

        -- Other

    from {{ source('deel_finwatch_stream', 'sardine_transaction_logs') }}
    where "_meta/op" != 'd'
)

select *
from final
