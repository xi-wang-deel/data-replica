-- DROP TABLE stitch.analytics.base_paid_performance;
-- CREATE TABLE stitch.analytics.base_paid_performance  AS
drop table if exists model_heap_and_ad_platforms;



create temp table model_heap_and_ad_platforms as

with base_days as (
    select generate_series('2019-10-01', now(), '1 day'::interval) as day
),

base_sessions as (

SELECT *
FROM analytics.base_sessions
WHERE user_type = 'website_user'

),
base_salesforce as (
    select * from (
    select "Email" as sf_email,
           "Name" as sf_name,
           "LeadSource" as sf_lead_source,
           "CreatedDate" as sf_lead_created_date,
           row_number() over (partition by "Email" order by "CreatedDate" desc) as sf_lead_created_date_rank,
           "First_Demo_Date__c" as sf_first_demo_date,
           "No_Show_Date__c" as sf_no_show_date,
           "IsConverted" as sf_is_converted,
           "ConvertedOpportunityId" as opportunity_id
    from "deel_salesfroce"."Lead"
    where lower("Name") not like '%test%'
    and "Email" is not null
    AND "LeadSource" = 'Inbound-Deel website'
    AND "Email" NOT ILIKE '%letsdeel%'
    AND "First_Demo_Date__c" IS NOT NULL
    ) tmp
    where tmp.sf_lead_created_date_rank = 1
),

channels_all as (
select
    s.heap_user_id,
    array_agg(
    s.channel order by s.heap_session_time::timestamp asc
    ) channel_array,
    array_agg(
    s.heap_session_time order by s.heap_session_time::timestamp asc
    ) channel_time_array,
    array_agg(
    utm_campaign order by heap_session_time::timestamp asc
    ) campaign_array,
    array_agg(
    utm_content order by heap_session_time::timestamp asc
    ) ad_array
from base_sessions s
group by 1
),

------------------------------------------------------------------------------------
heap_users_who_submitted AS (
    SELECT user_id,
           lower(trim(work_email)) AS work_email,
           time_of_submission
    FROM (
             SELECT user_id,
                    work_email,
                    time_of_submission,
                    row_number() over (PARTITION BY lower(trim(work_email)) ORDER BY time_of_submission ASC) as submission_per_user
             FROM (
                      -- deduplicating to have only one submission per user_id, the oldest one
                      SELECT *,
                             row_number() over (PARTITION BY user_id ORDER BY time_of_submission ASC) as submission_per_user
                      FROM (
                               SELECT user_id,
                                      time as time_of_submission,
                                      work_email
                               from "heap"."website_submit_book_a_demo"
                               UNION ALL
                               SELECT user_id,
                                      time as time_of_submission,
                                      coalesce(work_mail, work_mail_2, work_mail_3)
                               from "heap"."website_submit_book_a_demo_v2"
                               UNION ALL
                               SELECT user_id,
                                      time as time_of_submission,
                                      work_email
                               from "heap"."website_click_demo_request_continue_1"
                               UNION ALL
                               SELECT user_id,
                                      time as time_of_submission,
                                      work_email
                               from "heap"."submit_request_a_demo"
                               UNION ALL
                               SELECT user_id,
                                      time as time_of_submission,
                                      work_emailx
                               from "heap"."website_submit_book_a_demo_get_domain"
                           ) two_events) deduplicated
             WHERE submission_per_user = 1
               AND work_email IS NOT NULL) dedups_2
    WHERE submission_per_user = 1),

channels_before_submission AS(
SELECT
    user_id,
    work_email,
    time_of_submission,
    array_agg(
    channel order by heap_session_time::timestamp asc
    ) channel_array,
    array_agg(
    utm_campaign order by heap_session_time::timestamp asc
    ) campaign_array,
    array_agg(
    utm_content order by heap_session_time::timestamp asc
    ) ad_array
FROM heap_users_who_submitted
JOIN base_sessions ON base_sessions.heap_user_id = heap_users_who_submitted.user_id AND heap_users_who_submitted.time_of_submission >= base_sessions.heap_session_time
-- using join (not left) to get rid of cases where submission happened but there is no session for that user. Some edge cases I don't understand, see -> https://metabase.deel.network/question/1967
-- also using time of submission greater than session times to have also sessions BEFORE submission
GROUP BY 1,2,3),

------------------------------------------------------------------------------------

attribution_all as (
select heap_user_id,
        date_trunc('day', unnest(array[first_touch_time, last_touch_time])::timestamp)::date period,
        unnest(array[first_touch, last_touch]) channel,
        unnest(array[campaign_first_touch,campaign_last_touch]) campaign,
        unnest(array[ad_first_touch,ad_last_touch]) ad,
        weights
from (
    select
        t.heap_user_id,
        t.channel_time_array[1] as first_touch_time,
        t.channel_time_array[array_length(t.channel_time_array, 1)] as last_touch_time,
        t.channel_array[1] as first_touch,
                CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN (array_remove(channel_array,'other'))[array_length(array_remove(channel_array,'other'),1)]
        ELSE channel_array[array_length(channel_array, 1)]
    END AS last_touch,
    campaign_array[1] as campaign_first_touch,
                CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN campaign_array[array_position(channel_array,CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN (array_remove(channel_array,'other'))[array_length(array_remove(channel_array,'other'),1)]
        ELSE channel_array[array_length(channel_array, 1)]
    END)]
        ELSE campaign_array[array_length(campaign_array, 1)]
    END AS campaign_last_touch,
    ad_array[1] as ad_first_touch,
        CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN ad_array[array_position(channel_array,CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN (array_remove(channel_array,'other'))[array_length(array_remove(channel_array,'other'),1)]
        ELSE channel_array[array_length(channel_array, 1)]
    END)]
        ELSE ad_array[array_length(ad_array, 1)]
    END AS ad_last_touch,
    0.5 as weights
    from channels_all t
    ) a
),

attribution_demo_booked as(
select
    period,
    unnest(array[first_touch, last_touch]) channel,
    unnest(array[campaign_first_touch,campaign_last_touch]) campaign,
    unnest(array[ad_first_touch,ad_last_touch]) ad,
    weights
FROM (
SELECT
    date_trunc('day',sf_lead_created_date::date)::date period,
    channel_array[1] as first_touch,
            CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN (array_remove(channel_array,'other'))[array_length(array_remove(channel_array,'other'),1)]
        ELSE channel_array[array_length(channel_array, 1)]
    END AS last_touch,
    campaign_array[1] as campaign_first_touch,
        CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN campaign_array[array_position(channel_array,CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN (array_remove(channel_array,'other'))[array_length(array_remove(channel_array,'other'),1)]
        ELSE channel_array[array_length(channel_array, 1)]
    END)]
        ELSE campaign_array[array_length(campaign_array, 1)]
    END AS campaign_last_touch,
    ad_array[1] as ad_first_touch,
        CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN ad_array[array_position(channel_array,CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN (array_remove(channel_array,'other'))[array_length(array_remove(channel_array,'other'),1)]
        ELSE channel_array[array_length(channel_array, 1)]
    END)]
        ELSE ad_array[array_length(ad_array, 1)]
    END AS ad_last_touch,
    0.5 as weights
FROM base_salesforce
JOIN channels_before_submission ON lower(trim(base_salesforce.sf_email)) = lower(trim(channels_before_submission.work_email))) a),

attribution_demo_completed as(
select
    period,
    unnest(array[first_touch, last_touch]) channel,
    unnest(array[campaign_first_touch,campaign_last_touch]) campaign,
    unnest(array[ad_first_touch,ad_last_touch]) ad,
    weights
FROM (
SELECT
    date_trunc('day',sf_lead_created_date::date)::date period,
    channel_array[1] as first_touch,
            CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN (array_remove(channel_array,'other'))[array_length(array_remove(channel_array,'other'),1)]
        ELSE channel_array[array_length(channel_array, 1)]
    END AS last_touch,
    campaign_array[1] as campaign_first_touch,
        CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN campaign_array[array_position(channel_array,CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN (array_remove(channel_array,'other'))[array_length(array_remove(channel_array,'other'),1)]
        ELSE channel_array[array_length(channel_array, 1)]
    END)]
        ELSE campaign_array[array_length(campaign_array, 1)]
    END AS campaign_last_touch,
    ad_array[1] as ad_first_touch,
        CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN ad_array[array_position(channel_array,CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN (array_remove(channel_array,'other'))[array_length(array_remove(channel_array,'other'),1)]
        ELSE channel_array[array_length(channel_array, 1)]
    END)]
        ELSE ad_array[array_length(ad_array, 1)]
    END AS ad_last_touch,
    0.5 as weights
FROM base_salesforce
JOIN channels_before_submission ON lower(trim(base_salesforce.sf_email)) = lower(trim(channels_before_submission.work_email))
where
    sf_no_show_date is null
    and sf_first_demo_date::timestamp <= now()) a
),

attribution_sqo as(
select
    period,
    unnest(array[first_touch, last_touch]) channel,
    unnest(array[campaign_first_touch,campaign_last_touch]) campaign,
    unnest(array[ad_first_touch,ad_last_touch]) ad,
    weights
FROM (
SELECT
    date_trunc('day',sf_lead_created_date::date)::date period,
    channel_array[1] as first_touch,
            CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN (array_remove(channel_array,'other'))[array_length(array_remove(channel_array,'other'),1)]
        ELSE channel_array[array_length(channel_array, 1)]
    END AS last_touch,
    campaign_array[1] as campaign_first_touch,
        CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN campaign_array[array_position(channel_array,CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN (array_remove(channel_array,'other'))[array_length(array_remove(channel_array,'other'),1)]
        ELSE channel_array[array_length(channel_array, 1)]
    END)]
        ELSE campaign_array[array_length(campaign_array, 1)]
    END AS campaign_last_touch,
    ad_array[1] as ad_first_touch,
        CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN ad_array[array_position(channel_array,CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN (array_remove(channel_array,'other'))[array_length(array_remove(channel_array,'other'),1)]
        ELSE channel_array[array_length(channel_array, 1)]
    END)]
        ELSE ad_array[array_length(ad_array, 1)]
    END AS ad_last_touch,
    0.5 as weights
FROM base_salesforce
JOIN channels_before_submission ON lower(trim(base_salesforce.sf_email)) = lower(trim(channels_before_submission.work_email))
where
    sf_is_converted IS TRUE) a
),

attribution_closed as(
select
    period,
    unnest(array[first_touch, last_touch]) channel,
    unnest(array[campaign_first_touch,campaign_last_touch]) campaign,
    unnest(array[ad_first_touch,ad_last_touch]) ad,
    weights
FROM (
SELECT
    date_trunc('day',sf_lead_created_date::date)::date period,
    channel_array[1] as first_touch,
            CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN (array_remove(channel_array,'other'))[array_length(array_remove(channel_array,'other'),1)]
        ELSE channel_array[array_length(channel_array, 1)]
    END AS last_touch,
    campaign_array[1] as campaign_first_touch,
        CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN campaign_array[array_position(channel_array,CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN (array_remove(channel_array,'other'))[array_length(array_remove(channel_array,'other'),1)]
        ELSE channel_array[array_length(channel_array, 1)]
    END)]
        ELSE campaign_array[array_length(campaign_array, 1)]
    END AS campaign_last_touch,
    ad_array[1] as ad_first_touch,
        CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN ad_array[array_position(channel_array,CASE
        WHEN array_length(array_remove(channel_array,'other'),1) > 0
        THEN (array_remove(channel_array,'other'))[array_length(array_remove(channel_array,'other'),1)]
        ELSE channel_array[array_length(channel_array, 1)]
    END)]
        ELSE ad_array[array_length(ad_array, 1)]
    END AS ad_last_touch,
    0.5 as weights
FROM base_salesforce
JOIN channels_before_submission ON lower(trim(base_salesforce.sf_email)) = lower(trim(channels_before_submission.work_email))
LEFT JOIN deel_salesfroce."Opportunity" o on o."Id" = base_salesforce.opportunity_id
where o."StageName" = 'Closed Won') a

),

attribution_all_aggregated AS(
select
    period,
    channel,
    campaign,
    sum(weights) as occurences,
    'attribution_all_aggregated' as category
from attribution_all
group by 1,2,3
ORDER BY 1 DESC),

attribution_demo_booked_aggregated AS(
select
    period,
    channel,
    campaign,
    sum(weights) as occurences,
    'attribution_demo_booked_aggregated' as category
from attribution_demo_booked
group by 1,2,3
ORDER BY 1 DESC),

attribution_demo_completed_aggregated AS(
select
    period,
    channel,
    campaign,
    sum(weights) as occurences,
    'attribution_demo_completed_aggregated' as category
from attribution_demo_completed
group by 1,2,3
ORDER BY 1 DESC),

attribution_sqo_aggregated AS(
select
    period,
    channel,
    campaign,
    sum(weights) as occurences,
    'attribution_sqo_aggregated' as category
from attribution_sqo
group by 1,2,3
ORDER BY 1 DESC),

attribution_closed_aggregated AS(
select
    period,
    channel,
    campaign,
    sum(weights) as occurences,
    'attribution_closed_aggregated' as category
from attribution_closed
group by 1,2,3
ORDER BY 1 DESC),

unioned AS(
    SELECT *
    FROM attribution_all_aggregated
    UNION ALL
    SELECT *
    FROM attribution_demo_booked_aggregated
    UNION ALL
    SELECT *
    FROM attribution_demo_completed_aggregated
    UNION ALL
    SELECT *
    FROM attribution_sqo_aggregated
    UNION ALL
    SELECT *
    FROM attribution_closed_aggregated
    ORDER BY 1 DESC, 5, 2, 4 DESC
),


------------------------------------------------------------------------------------
facebook as (
    select
        DATE_TRUNC('day',date_start) AS day,
        adset_id as campaign_id,
        adset_name AS campaign_name,
        'facebook_paid_ads' as channel,
        SUM(COALESCE(inline_link_clicks,0)) AS clicks,
        SUM(COALESCE(impressions,0)) AS impressions,
        SUM(COALESCE(value,0)) as conversions,
        SUM(COALESCE(spend,0) + COALESCE(social_spend,0)) as amount_usd
    FROM "facebooktest"."ads_insights" ai
    LEFT JOIN "facebooktest"."ads_insights__actions" aia
        ON ai.ad_id = aia._sdc_source_key_ad_id
        AND ai.date_start = aia._sdc_source_key_date_start
        AND aia.action_type = 'offsite_conversion.custom.257027565834385'
    GROUP BY 1,2,3,4
    ORDER BY 1 DESC
),

google as (
    select
        DATE_TRUNC('day',day) AS day,
        "campaignID" as campaign_id,
        campaign as campaign_name,
        'google_paid_ads' as channel,
        SUM(COALESCE(clicks,0)) AS clicks,
        SUM(COALESCE(impressions,0)) AS impressions,
        SUM(COALESCE(conversions,0)) AS conversions,
        SUM(COALESCE(cost/1000000,0)) as amount_usd
    FROM (
        SELECT *,
        RANK() OVER (PARTITION BY day, "_sdc_customer_id"
                     ORDER BY _sdc_report_datetime DESC)
        FROM "google_ads"."AD_PERFORMANCE_REPORT"
        ORDER BY day ASC
       ) AS latest
    WHERE latest.rank = 1
    GROUP BY 1,2,3,4
    ORDER BY 1 DESC
),

linkedin as (
    select
        DATE_TRUNC('day',start_at) as day,
        campaign_id,
        linkedin_ads.campaigns.name as campaign_name,
        'linkedin_paid_ads' as channel,
        SUM(COALESCE(clicks,0)) AS clicks,
        SUM(COALESCE(impressions,0)) AS impressions,
        SUM(COALESCE(external_website_post_click_conversions,0)) AS conversions,
        SUM(COALESCE(cost_in_usd,0)) as amount_usd
    from linkedin_ads.ad_analytics_by_creative
    LEFT JOIN linkedin_ads.creatives ON linkedin_ads.creatives.id = linkedin_ads.ad_analytics_by_creative.creative_id
    LEFT JOIN linkedin_ads.campaigns ON linkedin_ads.creatives.campaign_id = linkedin_ads.campaigns.id
    LEFT JOIN linkedin_ads.campaign_groups ON linkedin_ads.campaigns.campaign_group_id = linkedin_ads.campaign_groups.id
    GROUP BY 1,2,3,4
    ORDER BY 1 DESC
),

all_platform_data AS (
    SELECT
        day,
        campaign_id::bigint,
        campaign_name,
        channel,
        clicks,
        impressions,
        conversions,
        amount_usd
    FROM facebook
    WHERE day >= '2021-06-01'
    UNION ALL
    SELECT
        day,
        campaign_id::bigint,
        campaign_name,
        channel,
        clicks,
        impressions,
        conversions,
        amount_usd
    FROM google
    WHERE day >= '2021-06-01'
    UNION ALL
    SELECT
        day,
        campaign_id::bigint,
        campaign_name,
        channel,
        clicks,
        impressions,
        conversions,
        amount_usd
    FROM linkedin
    WHERE day >= '2021-06-01'
    ORDER BY 1 DESC, 4, 2
),
------------------------------------------------------------------------------------

final_heap_model AS(
    SELECT
        --DATE_TRUNC('week', period),
        period,
        channel,
        CASE
            WHEN campaign = 'APAC-T1_Prosp_SC_GRP-FNC_Sml'
                THEN 'APAC-T1_Prosp_SC_HR-GRP-FNC_Sml'
             WHEN campaign = 'EMEA-T1_Prosp_SC_GRP-FNC_Lrg'
                THEN 'EMEA-T1_Prosp_SC_HR-GRP-FNC_Lrg'
             WHEN campaign = 'EMEA-T1_Prosp_SC_GRP-FNC_Med'
                THEN 'EMEA-T1_Prosp_SC_HR-GRP-FNC_Med'
            WHEN campaign = 'EMEA-T1_Prosp_SC_GRP-FNC_Mid'
                THEN 'EMEA-T1_Prosp_SC_HR-GRP-FNC_Mid'
            WHEN campaign = 'EMEA-T1_Prosp_SC_GRP-FNC_Sml'
                THEN 'EMEA-T1_Prosp_SC_HR-GRP-FNC_Sml'
            WHEN campaign = 'EMEA-T1_Prosp_TXT_HR-GRP-FNC_Sml'
                THEN 'EMEA-T1_Prosp_TXT_HR-GRP-SNR_Sml'
            ELSE campaign
        END AS campaign,
        SUM(CASE WHEN category = 'attribution_all_aggregated' THEN occurences ELSE 0 END) AS attribution_all,
        SUM(CASE WHEN category = 'attribution_demo_booked_aggregated' THEN occurences ELSE 0 END) AS attribution_demo_booked,
        SUM(CASE WHEN category = 'attribution_demo_completed_aggregated' THEN occurences ELSE 0 END) AS attribution_demo_completed,
        SUM(CASE WHEN category = 'attribution_sqo_aggregated' THEN occurences ELSE 0 END) AS attribution_sqo,
        SUM(CASE WHEN category = 'attribution_closed_aggregated' THEN occurences ELSE 0 END) AS attribution_closed
    FROM unioned
    WHERE period >= '2021-06-01'
    AND channel IN ('linkedin_paid_ads','google_paid_ads','facebook_paid_ads')
    GROUP BY 1,2,3
    ORDER BY 1 DESC, 2,3
)

-- SELECT *
-- FROM all_platform_data
-- WHERE campaign_name = 'NAM_Prosp_HR-TTL-INT'
-- model_heap_and_ad_platforms AS(
    SELECT
        COALESCE(a.day,b.day,final_heap_model.period) AS day,
        COALESCE(a.channel,b.channel,final_heap_model.channel) AS channel,
        COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign,'campaign_not_available') AS campaign,
        CASE
            WHEN COALESCE(a.channel,b.channel,final_heap_model.channel) = 'google_paid_ads' AND COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%brand%' AND COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%search%' AND COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) NOT ILIKE '%non%'
                THEN 'search-brand'
            WHEN COALESCE(a.channel,b.channel,final_heap_model.channel) = 'google_paid_ads' AND COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%search%'
                THEN 'search-nonbrand'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign)  ILIKE '%prosp%'
                THEN 'prospecting'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign)  ILIKE '%retarget%'
                    OR COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign)  ILIKE '%rtg%'
                    OR COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%remarket%'
                THEN 'retargeting'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign)  ILIKE '%brand%'
                THEN 'branding'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'Full Video_Awareness'
                THEN 'branding'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'Full Video'
                THEN 'branding'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'KB - Website Visitors L60 - Demo Page  - Static'
                THEN 'retargeting'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'KB+-+Website+Visitors+L60+-+Demo+Page++-+Static'
                THEN 'retargeting'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'KB - Job Titles - Conversation Ads - NA'
                THEN 'prospecting'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'KB - Target List - Conversation Ads - NA'
                THEN 'prospecting'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'Website Conversions - Jan 19th - Non list'
                THEN 'prospecting'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'Website conversions - Jan 19, 2021'
                THEN 'prospecting'
            ELSE 'other'
        END as   campaign_type,
        COALESCE(a.clicks,b.clicks,0) AS clicks,
        COALESCE(a.impressions,b.impressions,0) AS impressions,
        COALESCE(a.conversions,b.conversions,0) AS conversions,
        COALESCE(a.amount_usd,b.amount_usd,0) AS spend,
        COALESCE(attribution_all,0) AS uniques,
        COALESCE(attribution_demo_booked,0) AS demos_booked,
        COALESCE(attribution_demo_completed,0) AS demos_complited,
        COALESCE(attribution_sqo,0) AS sqos,
        COALESCE(attribution_closed,0) AS closed
    FROM final_heap_model
    FULL OUTER JOIN (SELECT * FROM all_platform_data WHERE channel IN ('linkedin_paid_ads','facebook_paid_ads')) a
        ON a.day = final_heap_model.period
        AND a.campaign_name = final_heap_model.campaign
    FULL OUTER JOIN (SELECT * FROM all_platform_data WHERE channel IN ('google_paid_ads')) b
        ON b.day = final_heap_model.period
        AND b.campaign_id::text = final_heap_model.campaign::text
ORDER BY 1 DESC,2,4 DESC;

-- SELECT *
-- FROM model_heap_and_ad_platforms
-- ORDER BY 1 DESC,2,4 DESC


/*************************
    Update and Insert
*************************/

-- This might not be needed - It can have a soft delete instead
-- delete from stitch.analytics.base_paid_performance bp
-- where not exists (select 1 from model_heap_and_ad_platforms p where bp.day = p.day and bp.channel = p.channel and bp.campaign = p.campaign);

-- Update
update stitch.analytics.base_paid_performance bp
set
    campaign_type   = p.campaign_type,
    clicks          = p.clicks,
    impressions     = p.impressions,
    conversions     = p.conversions,
    spend           = p.spend,
    uniques         = p.uniques,
    demos_booked    = p.demos_booked,
    demos_complited = p.demos_complited,
    sqos            = p.sqos,
    closed          = p.closed
from
    model_heap_and_ad_platforms p
where
    bp.day = p.day
    and bp.channel = p.channel
    and bp.campaign = p.campaign
    and (
        bp.campaign_type   != p.campaign_type or
        bp.clicks          != p.clicks or
        bp.impressions     != p.impressions or
        bp.conversions     != p.conversions or
        bp.spend           != p.spend or
        bp.uniques         != p.uniques or
        bp.demos_booked    != p.demos_booked or
        bp.demos_complited != p.demos_complited or
        bp.sqos            != p.sqos or
        bp.closed          != p.closed
    );

-- Insert
insert into stitch.analytics.base_paid_performance(
    day,
    channel,
    campaign,
    campaign_type,
    clicks,
    impressions,
    conversions,
    spend,
    uniques,
    demos_booked,
    demos_complited,
    sqos,
    closed
)
select
    day,
    channel,
    campaign,
    campaign_type,
    clicks,
    impressions,
    conversions,
    spend,
    uniques,
    demos_booked,
    demos_complited,
    sqos,
    closed
from model_heap_and_ad_platforms p
where not exists(select 1 from stitch.analytics.base_paid_performance bp where bp.day = p.day and bp.channel = p.channel and bp.campaign = p.campaign)
order by 1 desc, 2,4 desc;

drop table if exists model_heap_and_ad_platforms;