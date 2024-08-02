{{
  config(
    materialized = 'view',
    schema = 'braze_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        id as dismiss_id,
        user_id,
        external_user_id,
        campaign_id,
        campaign_name,
        cast(time as timestamp) as dismiss_time
    from
        {{ source('braze_currents', 'users_messages_contentcard_dismiss') }}
)

select * from final
