{{config({
    "schema": "attribution",
    "tags": ["attribution_model"]
  })
}}

with channels_per_user as (
    select *
        --FROM TRANSFORMATION.DBT_HEAP.CHANNELS_PER_USER
    from
        {{ref('channels_per_user')}}
),

unioned as(
    select
        HEAP_USER_ID,
        COUNTRY_FIRST_TOUCH,
        TIME_FIRST_TOUCH,
        CHANNEL_FIRST_TOUCH,
        CAMPAIGN_FIRST_TOUCH,
        AD_FIRST_TOUCH
    from CHANNELS_PER_USER
    union all
    select
        HEAP_USER_ID,
        COUNTRY_LAST_TOUCH,
        TIME_LAST_TOUCH,
        CHANNEL_LAST_TOUCH,
        CAMPAIGN_LAST_TOUCH,
        AD_LAST_TOUCH
    from CHANNELS_PER_USER)


select
    heap_user_id,
    country_first_touch country,
    time_first_touch period,
    channel_first_touch channel,
    campaign_first_touch campaign,
    ad_first_touch ad,
    0.5 weight
from unioned

