-- stg_gong_data_cloud__calls.sql

{{ config(
    materialized = 'view',
    schema = 'gong_deel',
    tags = ['bi_daily']
) }}

with final as (
    select
        -- IDs
        conversation_id,
        owner_id,
        workspace_id,
        conversation_key,

        -- String
        status,
        title,

        --Call Summary
        call_spotlight_brief,
        call_spotlight_key_points,
        call_spotlight_next_steps,

        -- Dates
        effective_start_datetime::date as call_start_date,

        -- Timestamps
        etl_modified_datetime as updated_at
    from {{ source('gong_data_cloud', 'calls') }}
    where is_deleted = false
)

select *
from final
