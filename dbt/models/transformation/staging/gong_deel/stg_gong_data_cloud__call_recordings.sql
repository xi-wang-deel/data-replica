-- stg_gong_data_cloud__call_recordings.sql

{{ config(
    materialized = 'view',
    schema = 'gong_deel',
    tags = ['bi_daily']
) }}

with final as (
    select
        -- IDs
        conversation_key,

        -- Strings
        media_type,
        language as call_language,

        -- Timestamps
        start_datetime,
        end_timetime as end_datetime,
        etl_modified_datetime as updated_at
    from {{ source('gong_data_cloud', 'call_recordings') }}
    where is_deleted = false
)

select *
from final
