-- stg_gong_data_cloud__conversation_trackers.sql

{{ config(
    materialized = 'view',
    schema = 'gong_deel',
    tags = ['bi_daily']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['tracker_id', 'conversation_key']) }} as unique_key,
        tracker_id,
        conversation_key,
        workspace_id,

        -- Numbers
        count as count_tracker,

        -- Timestamps
        etl_modified_datetime as updated_at
    from {{ source('gong_data_cloud', 'conversation_trackers') }}
    where is_deleted = false
)

select *
from final
