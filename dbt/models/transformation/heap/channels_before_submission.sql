{{config({
    "schema": "heap",
    "tags": ["attribution_model"]
  })
}}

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

with users_who_submitted_demo_from as(
    select *
    from {{ ref('users_who_submitted_demo_form') }}
),

base_sessions as(
    select *
    from {{ ref('base_sessions') }}
),

joined as(
  select
    user_id,
    work_email,
    time_of_submission,
    HEAP_SESSION_TIME,
    country,
    CHANNEL,
    UTM_CAMPAIGN,
    UTM_CONTENT,
    utm_term
    --row_number() over (partition by WORK_EMAIL order by HEAP_SESSION_TIME ASC)
--     array_agg(channel)WITHIN GROUP (order by heap_session_time::timestamp asc) channel_array,
--     array_agg(utm_campaign)WITHIN GROUP (order by heap_session_time::timestamp asc) campaign_array,
--     array_agg(utm_content)WITHIN GROUP (order by heap_session_time::timestamp asc) ad_array
    from users_who_submitted_demo_from
    join base_sessions
        on base_sessions.heap_user_id = users_who_submitted_demo_from.user_id
        and users_who_submitted_demo_from.time_of_submission >= base_sessions.heap_session_time
    ),

channel_array as(
    select
        work_email,
        array_agg(channel)within group (order by heap_session_time::timestamp asc) channel_array
    FROM joined
    group by 1),

other_check AS(
    select
        work_email,
        --CHANNEL_ARRAY,
        case
            when array_size(ARRAY_REMOVE_JS(channel_array,'other'::variant)) > 0
                then 'not_only_other'
                else 'only_other'
        end as other_check
    from channel_array),

other_cleaned as(
    select
        work_email,
        time_of_submission,
        heap_session_time,
        country,
        channel,
        utm_campaign,
        utm_content,
        utm_term,
        row_number() over (partition by WORK_EMAIL order by HEAP_SESSION_TIME asc) order_of_sessions
    from (
    select *,
           case when other_check = 'not_only_other' and channel = 'other'
               then 'to_be_removed'
            else 'to_stay'
            end as other_removal
    from joined
    join other_check using (work_email))
    where other_removal = 'to_stay'),

attribution_added as(
    select
        *,
        first_value(country respect nulls) over (partition by work_email order by heap_session_time asc) as country_first_touch,
        last_value(country respect nulls) over (partition by work_email order by heap_session_time asc) as country_last_touch,
        first_value(channel respect nulls) over (partition by work_email order by heap_session_time asc) as channel_first_touch,
        last_value(channel respect nulls) over (partition by work_email order by heap_session_time asc) as channel_last_touch,
        first_value(utm_campaign respect nulls) over (partition by work_email order by heap_session_time asc) as campaign_first_touch,
        last_value(utm_campaign respect nulls) over (partition by work_email order by heap_session_time asc) as campaign_last_touch,
        first_value(utm_content respect nulls) over (partition by work_email order by heap_session_time asc) as ad_first_touch,
        last_value(utm_content respect nulls) over (partition by work_email order by heap_session_time asc) as ad_last_touch,
        first_value(utm_term respect nulls) over (partition by work_email order by heap_session_time asc) as keyword_first_touch,
        last_value(utm_term respect nulls) over (partition by work_email order by heap_session_time asc) as keyword_last_touch
    from other_cleaned),

backfill as(
    select
        lower(lb.work_email) as work_email,
        lb.date::timestamp as time_of_submission,
        null as country_first_touch,
        null as country_last_touch,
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
        lb.utm_term as keyword_last_touch
    from {{ ref('leads_backfill') }} as lb
    where lb.utm_source not in ('sendgrid.com')
        and lower(work_email) not in (select distinct work_email from attribution_added)
    qualify row_number() over (partition by lower(lb.work_email) order by lb.date) = 1
)

select distinct
    work_email,
    time_of_submission,
    country_first_touch,
    country_last_touch,
    channel_first_touch,
    channel_last_touch,
    campaign_first_touch,
    campaign_last_touch,
    ad_first_touch,
    ad_last_touch,
    keyword_first_touch,
    keyword_last_touch
from attribution_added
union
select *
from backfill