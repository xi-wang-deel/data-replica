{{
  config(
    materialized = 'view',
    schema = 'braze_deel'
  )
}}

with final as (
    select
        id as impression_id,
        user_id,
        external_user_id,
        campaign_id,
        campaign_name,
        time::timestamp_tz(9) as impression_time
    from
        {{ source('braze_currents', 'users_messages_contentcard_impression') }}
)

select * from final
