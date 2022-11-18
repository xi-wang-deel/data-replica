{{ config({
    "schema": "heap",
    "tags": ["attribution_model"]
  }) }}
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
        channel_group,
        channel,
        utm_campaign,
        utm_content
        --     array_agg(channel) WITHIN GROUP (order by heap_session_time::timestamp asc)  channel_array,
        --     array_agg(heap_session_time) WITHIN GROUP (order by heap_session_time::timestamp asc) channel_time_array,
        --     array_agg(utm_campaign) WITHIN GROUP (order by heap_session_time::timestamp asc) campaign_array,
        --     array_agg(utm_content) WITHIN GROUP (order by heap_session_time::timestamp asc) ad_array
        --FROM TRANSFORMATION.DBT_HEAP.BASE_SESSIONS
    from {{ ref('base_sessions') }}
    where channel != 'internal_deel_testing'
--from DEV_TRANSFORMATION.DBT_HEAP.BASE_SESSIONS
),

channel_array as (
    select
        heap_user_id,
        array_agg(
        channel) within
    group (order by heap_session_time::timestamp asc) as channel_array
    from base
    group by 1
),

    other_check as (
    select
        heap_user_id,
        case
        when array_size(
        array_remove_js(
        channel_array, 'other'::variant)) > 0
        then 'not_only_other'
        else 'only_other'
        end as other_check
    from channel_array
),

other_cleaned_base as (
select
    b.*,
    case when o.other_check = 'not_only_other' and b.channel = 'other' then 'to_be_removed'
         else 'to_stay'
    end as other_removal
from base b
join other_check o
    on b.heap_user_id = o.heap_user_id
),

other_cleaned as (
    select
        heap_user_id,
        heap_session_time,
        country,
        channel_group,
        channel,
        utm_campaign,
        utm_content,
        row_number() over (partition by heap_user_id order by heap_session_time asc) as order_of_sessions
    from other_cleaned_base
    where
        other_removal = 'to_stay'
),

attribution_added as (
    select
        *,
        first_value(country respect nulls) over (partition by heap_user_id order by heap_session_time asc) as country_first_touch,
        last_value(country respect nulls) over (partition by heap_user_id order by heap_session_time asc) as country_last_touch,
        first_value(heap_session_time respect nulls) over (partition by heap_user_id order by heap_session_time asc) as time_first_touch,
        last_value(heap_session_time respect nulls) over (partition by heap_user_id order by heap_session_time asc) as time_last_touch,
        first_value(channel_group respect nulls) over (partition by heap_user_id order by heap_session_time asc) as channel_group_first_touch,
        last_value(channel_group respect nulls) over (partition by heap_user_id order by heap_session_time asc) as channel_group_last_touch,
        first_value(channel respect nulls) over (partition by heap_user_id order by heap_session_time asc) as channel_first_touch,
        last_value(channel respect nulls) over (partition by heap_user_id order by heap_session_time asc) as channel_last_touch,
        first_value(utm_campaign respect nulls) over (partition by heap_user_id order by heap_session_time asc) as campaign_first_touch,
        last_value(utm_campaign respect nulls) over (partition by heap_user_id order by heap_session_time asc) as campaign_last_touch,
        first_value(utm_content respect nulls) over (partition by heap_user_id order by heap_session_time asc) as ad_first_touch,
        last_value(utm_content respect nulls) over (partition by heap_user_id order by heap_session_time asc) as ad_last_touch
    from
        other_cleaned
)

select distinct
    heap_user_id,
    country_first_touch,
    country_last_touch,
    time_first_touch,
    time_last_touch,
    channel_group_first_touch,
    channel_group_last_touch,
    channel_first_touch,
    channel_last_touch,
    campaign_first_touch,
    campaign_last_touch,
    ad_first_touch,
    ad_last_touch
from
    attribution_added
