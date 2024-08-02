{{
  config(
    materialized = 'view',
    schema = 'braze_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        id as unsubscribe_id,
        user_id,
        external_user_id,
        campaign_id,
        campaign_name,
        cast(time as timestamp) as unsubscribe_time
    from
        {{ source('braze_currents', 'users_messages_email_unsubscribe') }}
)

select * from final
