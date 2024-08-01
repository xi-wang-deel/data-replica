{{
  config(
    materialized = 'view',
    schema = 'braze',
    tags = ['braze']
  )
}}

with final as (
    select
        id as delivery_id,
        user_id,
        external_user_id,
        campaign_id,
        campaign_name,
        cast(time as timestamp) as delivery_time
    from
        {{ source('braze_currents', 'users_messages_email_delivery') }}
)

select * from final
