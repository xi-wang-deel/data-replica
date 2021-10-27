{{config({
    "schema": "heap",
    "tags": ["attribution_model"]
  })
}}
-- USE DATABASE DEV_TRANSFORMATION;
-- USE SCHEMA DBT_HEAP;
-- CREATE OR REPLACE FUNCTION array_remove_js(ARR variant, VAL variant)
-- returns array
-- language javascript
-- as '
-- return ARR.filter(function(item) {
--     return item !== VAL
-- })
-- ';

with base as (
    select
        heap_user_id,
        heap_session_time,
        country,
        channel,
        utm_campaign,
        utm_content
        --     array_agg(channel) WITHIN GROUP (order by heap_session_time::timestamp asc)  channel_array,
        --     array_agg(heap_session_time) WITHIN GROUP (order by heap_session_time::timestamp asc) channel_time_array,
        --     array_agg(utm_campaign) WITHIN GROUP (order by heap_session_time::timestamp asc) campaign_array,
        --     array_agg(utm_content) WITHIN GROUP (order by heap_session_time::timestamp asc) ad_array
        --FROM TRANSFORMATION.DBT_HEAP.BASE_SESSIONS
    from {{ref('base_sessions')}}
--from DEV_TRANSFORMATION.DBT_HEAP.BASE_SESSIONS
),

channel_array as (
    select
        heap_user_id,
        array_agg(
        channel) within
    group (order by HEAP_SESSION_TIME::timestamp asc) channel_array
    from base
    group by 1
),

    other_check as (
    select
        HEAP_USER_ID,
        case
        when array_size(
        ARRAY_REMOVE_JS(
        channel_array, 'other'::variant)) > 0
        then 'not_only_other'
        else 'only_other'
        end as other_check
    from channel_array
),

other_cleaned as (
    select
        HEAP_USER_ID,
        HEAP_SESSION_TIME,
        country,
        CHANNEL,
        UTM_CAMPAIGN,
        UTM_CONTENT,
        row_number() over (partition by HEAP_USER_ID order by HEAP_SESSION_TIME asc) order_of_sessions
    from
        (
        select *,
            case when other_check = 'not_only_other' and channel = 'other'
            then 'to_be_removed'
            else 'to_stay'
            end as other_removal
        from base
            join other_check using (heap_user_id))
    where
        other_removal = 'to_stay'),

attribution_added as (
    select
        *,
        FIRST_VALUE(
        country respect nulls) over (
        partition by HEAP_USER_ID order by HEAP_SESSION_TIME asc) as country_first_touch,
        LAST_VALUE(
        country respect nulls) over (
        partition by HEAP_USER_ID order by HEAP_SESSION_TIME asc) as country_last_touch,
        FIRST_VALUE(
        HEAP_SESSION_TIME respect nulls) over (
        partition by HEAP_USER_ID order by HEAP_SESSION_TIME asc) as time_first_touch,
        LAST_VALUE(
        HEAP_SESSION_TIME respect nulls) over (
        partition by HEAP_USER_ID order by HEAP_SESSION_TIME asc) as time_last_touch,
        FIRST_VALUE(
        channel respect nulls) over (
        partition by HEAP_USER_ID order by HEAP_SESSION_TIME asc) as channel_first_touch,
        LAST_VALUE(
        channel respect nulls) over (
        partition by HEAP_USER_ID order by HEAP_SESSION_TIME asc) as channel_last_touch,
        FIRST_VALUE(
        UTM_CAMPAIGN respect nulls) over (
        partition by HEAP_USER_ID order by HEAP_SESSION_TIME asc) as campaign_first_touch,
        LAST_VALUE(
        UTM_CAMPAIGN respect nulls) over (
        partition by HEAP_USER_ID order by HEAP_SESSION_TIME asc) as campaign_last_touch,
        FIRST_VALUE(
        UTM_CONTENT respect nulls) over (
        partition by HEAP_USER_ID order by HEAP_SESSION_TIME asc) as ad_first_touch,
        LAST_VALUE(
        UTM_CONTENT respect nulls) over (
        partition by HEAP_USER_ID order by HEAP_SESSION_TIME asc) as ad_last_touch
    from
        other_cleaned
)

select
    distinct
    HEAP_USER_ID,
    country_first_touch,
    country_last_touch,
    time_first_touch,
    time_last_touch,
    channel_first_touch,
    channel_last_touch,
    campaign_first_touch,
    campaign_last_touch,
    ad_first_touch,
    ad_last_touch
from
    attribution_added
