-- int_gong_user_activities.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['bi_daily']
) }}

with user_activity as (
    select *
    from {{ ref('stg_gong_data_cloud__user_conversation_gong_activities') }}
),

users as (
    select *
    from {{ ref('stg_gong_data_cloud__users') }}
),

final as (
    select
        -- IDs
        ua.unique_key,
        ua.conversation_key,

        -- Strings
        concat(users.first_name, ' ', users.last_name) as user_name,
        users.email_address as user_email,
        ua.activity_type,

        -- Numerics

        -- Date
        ua.activity_date
    from user_activity as ua
        left join users
            on users.user_id = ua.user_id
)

select *
from final