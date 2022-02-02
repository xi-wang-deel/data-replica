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

with users_who_downloaded as (
    select
        rfs.user_id,
        rfs.time as time_of_submission,
        lower(iff(rfs.time <= '2021-12-29 12:03:00.574000000 +00:00', rfs.email, rfs.businesstype)) as email_cleaned,
        rfs.path as gated_asset_path
    from {{ source('heap','resources_form_submission') }} as rfs
    where email_cleaned is not null
        and email_cleaned ilike '%@%'
        and not email_cleaned ilike any('%letsdeel.com%','asd@sad.com','asdas@asdsa.com')
        and rfs.domain = 'www.letsdeel.com'
    qualify row_number() over (partition by email_cleaned,gated_asset_path order by time_of_submission) = 1
    order by rfs.time desc
),

joined_submissions_with_sessions as(
    select
        uwd.user_id,
        uwd.time_of_submission,
        uwd.email_cleaned as email,
        uwd.gated_asset_path,
        bs.heap_session_time,
        bs.country,
        bs.channel,
        bs.utm_campaign,
        bs.utm_content,
        bs.utm_term
    from users_who_downloaded uwd
    join {{ ref('base_sessions') }} as bs
        on bs.heap_user_id = uwd.user_id
        and uwd.time_of_submission + interval '1 minute' >= bs.heap_session_time
),

channel_array as(
    select
        email,
        gated_asset_path,
        array_agg(channel)within group (order by heap_session_time::timestamp asc) channel_array
    from joined_submissions_with_sessions
    group by 1,2),

other_check AS(
    select
        email,
        gated_asset_path,
        case
            when array_size(ARRAY_REMOVE_JS(channel_array,'other'::variant)) > 0
                then 'not_only_other'
                else 'only_other'
        end as other_check
    from channel_array),

other_cleaned as(
    select
        user_id,
        time_of_submission,
        email,
        gated_asset_path,
        heap_session_time,
        country,
        channel,
        utm_campaign,
        utm_content,
        utm_term,
        row_number() over (partition by email,gated_asset_path order by heap_session_time asc) order_of_sessions
    from (
        select
            user_id,
            time_of_submission,
            email,
            gated_asset_path,
            heap_session_time,
            country,
            channel,
            utm_campaign,
            utm_content,
            utm_term,
            case
                when other_check = 'not_only_other' and channel = 'other'
                   then 'to_be_removed'
                else 'to_stay'
            end as other_removal
        from
            joined_submissions_with_sessions
            join other_check
                using (email))
    where other_removal = 'to_stay'),

attribution_added as(
    select
        email,
        gated_asset_path,
        time_of_submission,
        first_value(country respect nulls) over (partition by email order by heap_session_time asc) as country_first_touch,
        last_value(country respect nulls) over (partition by email order by heap_session_time asc) as country_last_touch,
        first_value(channel respect nulls) over (partition by email order by heap_session_time asc) as channel_first_touch,
        last_value(channel respect nulls) over (partition by email order by heap_session_time asc) as channel_last_touch,
        first_value(utm_campaign respect nulls) over (partition by email order by heap_session_time asc) as campaign_first_touch,
        last_value(utm_campaign respect nulls) over (partition by email order by heap_session_time asc) as campaign_last_touch,
        first_value(utm_content respect nulls) over (partition by email order by heap_session_time asc) as ad_first_touch,
        last_value(utm_content respect nulls) over (partition by email order by heap_session_time asc) as ad_last_touch,
        first_value(utm_term respect nulls) over (partition by email order by heap_session_time asc) as keyword_first_touch,
        last_value(utm_term respect nulls) over (partition by email order by heap_session_time asc) as keyword_last_touch
    from other_cleaned)

select distinct
    email,
    gated_asset_path,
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
