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
        created_at,
        updated_at,
        _fivetran_deleted,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_eor_experience', 'adjustment_histories') }}
    where _fivetran_deleted = false
)

select *
from final
