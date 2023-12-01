-- stg_gong_data_cloud__trackers.sql

{{ config(
    materialized = 'view',
    schema = 'gong_deel',
    tags = ['bi_daily']
) }}

with final as (
    select
        -- IDs
        tracker_id,
        workspace_id,

        -- Strings
        tracker_type,
        name as tracker_name,

        -- Timestamps
        etl_modified_datetime as updated_at
    from {{ source('gong_data_cloud', 'trackers') }}
    where is_deleted = false
)

select *
from final
