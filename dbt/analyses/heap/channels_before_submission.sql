{{ config({
    "schema": "heap",
    "tags": ["attribution_model"],
    "enabled": False
}) }}

-- USE DATABASE TRANSFORMATION;
-- USE SCHEMA DBT_HEAP;
-- CREATE OR REPLACE FUNCTION array_remove_js(ARR variant, VAL variant)
-- returns array
-- language javascript
-- as '
-- return ARR.filter(function(item) {
--     return item !== VAL
-- })
-- ';

with users_who_submitted_demo_from as (
    select *
    from {{ ref('users_who_submitted_demo_form') }}
),

base_sessions as (
    select *
    from {{ ref('base_sessions') }}
    where channel != 'internal_deel_testing'
),

joined as (
  select
    usdf.user_id,
    usdf.work_email,
    usdf.time_of_submission,
    bs.heap_session_time,
    bs.country,
    bs.channel_group,
    bs.channel,
    bs.device_type,
    bs.utm_campaign,
    bs.utm_content,
    bs.utm_term,
    bs.utm_place
    -- row_number() over (partition by work_email order by heap_session_time asc)
    -- array_agg(channel)within group (order by heap_session_time::timestamp asc) channel_array,
    -- array_agg(utm_campaign)within group (order by heap_session_time::timestamp asc) campaign_array,
    -- array_agg(utm_content)within group (order by heap_session_time::timestamp asc) ad_array
    from users_who_submitted_demo_from usdf
    join base_sessions bs
        on bs.heap_user_id = usdf.user_id
        and usdf.time_of_submission >= bs.heap_session_time
),

channel_array as (
    select
        work_email,
        array_agg(channel) within group (order by heap_session_time::timestamp asc) as channel_array
    from joined
    group by 1
),

other_check as (
    select
        work_email,
        --channel_array,
        case
            when array_size(array_remove_js(channel_array, 'other'::variant)) > 0
                then 'not_only_other'
                else 'only_other'
        end as other_check
    from channel_array
),

other_cleaned as (
    select
        jo.user_id,
        jo.work_email,
        jo.time_of_submission,
        jo.heap_session_time,
        jo.country,
        jo.channel_group,
        jo.channel,
        jo.device_type,
        jo.utm_campaign,
        jo.utm_content,
        jo.utm_term,
        jo.utm_place,
        case 
            when oc.other_check = 'not_only_other' and jo.channel = 'other' then 'to_be_removed'
            else 'to_stay'
        end as other_removal,
        row_number() over (partition by jo.work_email order by jo.heap_session_time asc) as order_of_sessions
    from joined jo
    join other_check oc
        on jo.work_email = oc.work_email
    where other_removal = 'to_stay'
),

attribution_added as (
    select
        *,
        first_value(country respect nulls) over (partition by work_email order by heap_session_time asc) as country_first_touch,
        last_value(country respect nulls) over (partition by work_email order by heap_session_time asc) as country_last_touch,
        first_value(device_type respect nulls) over (partition by work_email order by heap_session_time asc) as device_first_touch,
        last_value(device_type respect nulls) over (partition by work_email order by heap_session_time asc) as device_last_touch,
        first_value(channel_group respect nulls) over (partition by work_email order by heap_session_time asc) as channel_group_first_touch,
        last_value(channel_group respect nulls) over (partition by work_email order by heap_session_time asc) as channel_group_last_touch,
        first_value(channel respect nulls) over (partition by work_email order by heap_session_time asc) as channel_first_touch,
        last_value(channel respect nulls) over (partition by work_email order by heap_session_time asc) as channel_last_touch,
        first_value(utm_campaign respect nulls) over (partition by work_email order by heap_session_time asc) as campaign_first_touch,
        last_value(utm_campaign respect nulls) over (partition by work_email order by heap_session_time asc) as campaign_last_touch,
        first_value(utm_content respect nulls) over (partition by work_email order by heap_session_time asc) as ad_first_touch,
        last_value(utm_content respect nulls) over (partition by work_email order by heap_session_time asc) as ad_last_touch,
        first_value(utm_term respect nulls) over (partition by work_email order by heap_session_time asc) as keyword_first_touch,
        last_value(utm_term respect nulls) over (partition by work_email order by heap_session_time asc) as keyword_last_touch,
        first_value(utm_place respect nulls) over (partition by work_email order by heap_session_time asc) as place_first_touch,
        last_value(utm_place respect nulls) over (partition by work_email order by heap_session_time asc) as place_last_touch
    from other_cleaned
),

google_camp_id_name_overwrite as (
    select distinct
        campaign_id,
        last_value(campaign_name) over (partition by campaign_id order by day) as campaign_name
    from {{ ref('stg_google_campaign_day_aggr') }}
)

select distinct
    a.user_id,
    a.work_email,
    a.time_of_submission,
    a.country_first_touch,
    a.country_last_touch,
    a.device_first_touch,
    a.device_last_touch,
    a.channel_group_first_touch,
    a.channel_group_last_touch,
    a.channel_first_touch,
    a.channel_last_touch,
    coalesce(gf.campaign_name, a.campaign_first_touch) as campaign_first_touch,
    coalesce(gl.campaign_name, a.campaign_last_touch) as campaign_last_touch,
    a.ad_first_touch,
    a.ad_last_touch,
    a.keyword_first_touch,
    a.keyword_last_touch,
    a.place_first_touch,
    a.place_last_touch
from attribution_added a
left join google_camp_id_name_overwrite gf
    on a.campaign_first_touch = gf.campaign_id::text
    and a.channel_first_touch = 'google_paid_ads'
    and a.campaign_first_touch rlike '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'
left join google_camp_id_name_overwrite gl
    on a.campaign_last_touch = gl.campaign_id::text
    and a.channel_last_touch = 'google_paid_ads'
    and a.campaign_last_touch rlike '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'
