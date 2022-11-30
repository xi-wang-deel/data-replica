{{ config({
    "schema": "heap",
    "tags": ["attribution_model"]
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
        --jo.user_id,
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

backfill as (
    select
        --null as user_id,
        lower(lb.work_email) as work_email,
        lb.date::timestamp as time_of_submission,
        null as country_first_touch,
        null as country_last_touch,
        null as device_first_touch,
        null as device_last_touch,
        case
            when lb.utm_source = 'google' then 'google'
            when lb.utm_source = 'bing' then 'bing'
            when lb.utm_source = 'facebook' then 'facebook'
            when lb.utm_source = 'linkedin' then 'linkedin'
            when lb.utm_source = 'capterra' then 'review-sites'
        end as channel_group_first_touch,
        case
            when lb.utm_source = 'google' then 'google'
            when lb.utm_source = 'bing' then 'bing'
            when lb.utm_source = 'facebook' then 'facebook'
            when lb.utm_source = 'linkedin' then 'linkedin'
            when lb.utm_source = 'capterra' then 'review-sites'
        end as channel_group_last_touch,
        case
            when lb.utm_source = 'google' then 'google_paid_ads'
            when lb.utm_source = 'bing' then 'bing_paid_ads'
            when lb.utm_source = 'facebook' then 'facebook_paid_ads'
            when lb.utm_source = 'linkedin' then 'linkedin_paid_ads'
            when lb.utm_source = 'capterra' then 'capterra_paid_ads'
        end as channel_first_touch,
        case
            when lb.utm_source = 'google' then 'google_paid_ads'
            when lb.utm_source = 'bing' then 'bing_paid_ads'
            when lb.utm_source = 'facebook' then 'facebook_paid_ads'
            when lb.utm_source = 'linkedin' then 'linkedin_paid_ads'
            when lb.utm_source = 'capterra' then 'capterra_paid_ads'
        end as channel_last_touch,
        lb.utm_campaign as campaign_first_touch,
        lb.utm_campaign as campaign_last_touch,
        null as ad_first_touch,
        null as ad_last_touch,
        lb.utm_term as keyword_first_touch,
        lb.utm_term as keyword_last_touch,
        null as place_first_touch,
        null as place_last_touch
    from {{ ref('leads_backfill') }} as lb
    where lb.utm_source not in ('sendgrid.com')
        and lower(work_email) not in (select distinct work_email from attribution_added)
    qualify row_number() over (partition by lower(lb.work_email) order by lb.date) = 1
)

select distinct
    --user_id,
    work_email,
    time_of_submission,
    country_first_touch,
    country_last_touch,
    device_first_touch,
    device_last_touch,
    channel_group_first_touch,
    channel_group_last_touch,
    channel_first_touch,
    channel_last_touch,
    campaign_first_touch,
    campaign_last_touch,
    ad_first_touch,
    ad_last_touch,
    keyword_first_touch,
    keyword_last_touch,
    place_first_touch,
    place_last_touch
from attribution_added
union
select *
from backfill
