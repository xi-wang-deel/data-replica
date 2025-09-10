-- stg_gong_data_cloud__user_conversation_gong_activities.sql

{{ config(
    materialized = 'view',
    schema = 'gong_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- PK
        row_id as unique_key,

        -- IDs
        user_id,
        conversation_key,

        -- Strings
        gong_activity_type as activity_type,

        -- Timestamps
        gong_activity_datetime::date as activity_date
    from {{ source('gong_data_cloud', 'user_conversation_gong_activities') }}
    where user_id is not null
)

select *
from final
