{{
  config(
    materialized = 'view',
    schema = 'braze_deel',
    tags = ['salesforce']
  )
}}

with final as (
    -- Our Braze Currents connector can sometimes push duplicate rows to our raw tables. A DISTINCT statement is needed to deduplicate.
    select distinct
        id as impression_id,
        user_id,
        external_user_id,
        coalesce(campaign_id, canvas_id) as campaign_id,
        coalesce(campaign_name, canvas_name) as campaign_name,
        time::timestamp_tz(9) as impression_time
    from
        {{ source('braze_currents', 'users_messages_contentcard_impression') }}
)

select * from final
