-- stg_deel_public__mass_upload_history_items.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as mass_upload_history_item_id,
        mass_upload_history_id,
        hourly_report_id,

        -- Timestamps
        created_at::timestamp_tz as created_at

    from {{ source('deel_public_stream', 'mass_upload_history_items') }}
    where
        "_meta/op" != 'd'
)

select *
from final
