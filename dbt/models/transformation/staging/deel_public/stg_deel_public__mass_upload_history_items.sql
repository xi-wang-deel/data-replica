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
        created_at

    from {{ source('deel_public', 'mass_upload_history_items') }}
    where
        _fivetran_deleted = false
)

select *
from final
