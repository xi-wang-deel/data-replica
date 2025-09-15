-- stg_gong_data_cloud__meetings.sql

{{ config(
    materialized = 'view',
    schema = 'gong_deel',
    tags = ['bi_daily']
) }}

with final as (
    select
        -- IDs
        conversation_key,
        conversation_id,
        call_id,
        call_conversation_key,
        organizer_user_id,

        -- String
        type,
        title,

        -- Booleans
        is_canceled,
        is_recurring,
        is_internal,
        is_all_day,

        -- Timestamps
        start_datetime,
        end_datetime,
        modified_datetime,
        etl_modified_datetime as updated_at

    from {{ source('gong_data_cloud', 'meetings') }}
    where is_deleted = false
    -- We filter on a specific workspace id to make sure we exclude 
    -- all recruitment calls and only pick up the sales calls
    and array_to_string(workspace_ids, ',') like '%6675085528863208102%'
)

select *
from final
