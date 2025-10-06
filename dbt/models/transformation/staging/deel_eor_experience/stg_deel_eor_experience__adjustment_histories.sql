-- stg_deel_eor_experience__adjustment_histories.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as adjustment_history_id,
        s3_file_id,
        adjustment_request_id,

        -- Strings
        description,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_eor_experience_stream', 'adjustment_histories') }}
    where "_meta/op" != 'd'
)

select *
from final
