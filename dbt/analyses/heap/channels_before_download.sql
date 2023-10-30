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

with users_who_downloaded as (
    select
        rfs.user_id,
        rfs.time as time_of_submission,
        lower(iff(rfs.time <= '2021-12-29 12:03:00.574000000 +00:00', rfs.email, rfs.businesstype)) as email_cleaned,
        rfs.path as gated_asset_path
    from --heap_raw.heap.resources_form_submission rfs
        {{ source('heap','resources_form_submission') }} as rfs
    where email_cleaned is not null
        and email_cleaned ilike '%@%'
        and not email_cleaned ilike any ('%deel.com%', 'asd@sad.com', 'asdas@asdsa.com')
        and rfs.domain in ('www.letsdeel.com', 'www.deel.com')
    qualify row_number() over (partition by email_cleaned,gated_asset_path order by time_of_submission) = 1
    order by rfs.time desc
),

joined_submissions_with_sessions as (
    select
        uwd.user_id,
        uwd.time_of_submission,
        uwd.email_cleaned as email,
        uwd.gated_asset_path,
        bs.heap_session_time,
        bs.country,
        bs.channel_group,
        bs.channel,
        bs.utm_campaign,
        bs.utm_content,
        bs.utm_term
    from users_who_downloaded uwd
    join {{ ref('base_sessions') }} as bs
        on bs.heap_user_id = uwd.user_id
        and uwd.time_of_submission + interval '1 minute' >= bs.heap_session_time
    where bs.channel != 'internal_deel_testing'
),

channel_array as (
    select
        email,
        gated_asset_path,
        array_agg(channel)within group (order by heap_session_time::timestamp asc) as channel_array
    from joined_submissions_with_sessions
    group by 1,2
),

other_check as (
    select
        email,
        gated_asset_path,
        case
            when array_size(array_remove_js(channel_array, 'other'::variant)) > 0
                then 'not_only_other'
                else 'only_other'
        end as other_check
    from channel_array
),

other_cleaned_base as (
select
    s.user_id,
    s.time_of_submission,
    s.email,
    s.gated_asset_path,
    s.heap_session_time,
    s.country,
    s.channel_group,
    s.channel,
    s.utm_campaign,
    s.utm_content,
    s.utm_term,
    case when o.other_check = 'not_only_other' and s.channel = 'other' then 'to_be_removed'
         else 'to_stay'
    end as other_removal
from
    joined_submissions_with_sessions s
    join other_check o
        on o.email = s.email
),

other_cleaned as (
    select
        user_id,
        time_of_submission,
        email,
        gated_asset_path,
        heap_session_time,
        country,
        channel_group,
        channel,
        utm_campaign,
        utm_content,
        utm_term,
        row_number() over (partition by email,gated_asset_path order by heap_session_time asc) as order_of_sessions
    from other_cleaned_base
    where other_removal = 'to_stay'
),

attribution_added as (
    select
        email,
        gated_asset_path,
        time_of_submission,
        first_value(country respect nulls) over (partition by email order by heap_session_time asc) as country_first_touch,
        last_value(country respect nulls) over (partition by email order by heap_session_time asc) as country_last_touch,
        first_value(channel_group respect nulls) over (partition by email order by heap_session_time asc) as channel_group_first_touch,
        last_value(channel_group respect nulls) over (partition by email order by heap_session_time asc) as channel_group_last_touch,
        first_value(channel respect nulls) over (partition by email order by heap_session_time asc) as channel_first_touch,
        last_value(channel respect nulls) over (partition by email order by heap_session_time asc) as channel_last_touch,
        first_value(utm_campaign respect nulls) over (partition by email order by heap_session_time asc) as campaign_first_touch,
        last_value(utm_campaign respect nulls) over (partition by email order by heap_session_time asc) as campaign_last_touch,
        first_value(utm_content respect nulls) over (partition by email order by heap_session_time asc) as ad_first_touch,
        last_value(utm_content respect nulls) over (partition by email order by heap_session_time asc) as ad_last_touch,
        first_value(utm_term respect nulls) over (partition by email order by heap_session_time asc) as keyword_first_touch,
        last_value(utm_term respect nulls) over (partition by email order by heap_session_time asc) as keyword_last_touch
    from other_cleaned
),

google_camp_id_name_overwrite as (
    select distinct
        campaign_id,
        last_value(campaign_name) over (partition by campaign_id order by day) as campaign_name
    from {{ ref('stg_google_campaign_day_aggr') }}
)

select distinct
    a.email,
    a.gated_asset_path,
    a.time_of_submission,
    a.country_first_touch,
    a.country_last_touch,
    a.channel_group_first_touch,
    a.channel_group_last_touch,
    a.channel_first_touch,
    a.channel_last_touch,
    coalesce(gf.campaign_name, a.campaign_first_touch) as campaign_first_touch,
    coalesce(gl.campaign_name, a.campaign_last_touch) as campaign_last_touch,
    a.ad_first_touch,
    a.ad_last_touch,
    a.keyword_first_touch,
    a.keyword_last_touch
from attribution_added a
left join google_camp_id_name_overwrite gf
    on a.campaign_first_touch = gf.campaign_id::text
    and a.channel_first_touch = 'google_paid_ads'
    and a.campaign_first_touch rlike '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'
left join google_camp_id_name_overwrite gl
    on a.campaign_last_touch = gl.campaign_id::text
    and a.channel_last_touch = 'google_paid_ads'
    and a.campaign_last_touch rlike '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'
