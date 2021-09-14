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

WITH users_who_submitted_demo_from AS(
    SELECT *
    FROM {{ref('users_who_submitted_demo_form')}}
),

base_sessions AS(
    SELECT *
    FROM {{ref('base_sessions')}}
),

joined AS(
  SELECT
    user_id,
    work_email,
    time_of_submission,
    HEAP_SESSION_TIME,
    country,
    CHANNEL,
    UTM_CAMPAIGN,
    UTM_CONTENT
    --row_number() OVER (PARTITION BY WORK_EMAIL ORDER BY HEAP_SESSION_TIME ASC)
--     array_agg(channel)WITHIN GROUP (order by heap_session_time::timestamp asc) channel_array,
--     array_agg(utm_campaign)WITHIN GROUP (order by heap_session_time::timestamp asc) campaign_array,
--     array_agg(utm_content)WITHIN GROUP (order by heap_session_time::timestamp asc) ad_array
    FROM users_who_submitted_demo_from
    JOIN base_sessions ON base_sessions.heap_user_id = users_who_submitted_demo_from.user_id AND users_who_submitted_demo_from.time_of_submission >= base_sessions.heap_session_time
    ),

channel_array AS(
    SELECT
        work_email,
        array_agg(channel)WITHIN GROUP (order by heap_session_time::timestamp asc) channel_array
    FROM joined
    GROUP BY 1),

other_check AS(
    SELECT
        WORK_EMAIL,
        --CHANNEL_ARRAY,
        CASE
            WHEN array_size(ARRAY_REMOVE_JS(channel_array,'other'::variant)) > 0
            THEN 'not_only_other'
            ELSE 'only_other'
        END AS other_check
    FROM channel_array),

other_cleaned AS(
    SELECT
        WORK_EMAIL,
        TIME_OF_SUBMISSION,
        HEAP_SESSION_TIME,
        country,
        CHANNEL,
        UTM_CAMPAIGN,
        UTM_CONTENT,
        row_number() OVER (PARTITION BY WORK_EMAIL ORDER BY HEAP_SESSION_TIME ASC) order_of_sessions
    FROM (
    SELECT *,
           CASE WHEN other_check = 'not_only_other' AND channel = 'other'
               THEN 'to_be_removed'
            ELSE 'to_stay'
            END AS other_removal
    FROM joined
    JOIN other_check USING (work_email))
    WHERE other_removal = 'to_stay'),

attribution_added AS(
    SELECT
        *,
        FIRST_VALUE(country RESPECT NULLS) OVER (PARTITION BY WORK_EMAIL ORDER BY HEAP_SESSION_TIME ASC) AS country_first_touch,
        LAST_VALUE(country RESPECT NULLS) OVER (PARTITION BY WORK_EMAIL ORDER BY HEAP_SESSION_TIME ASC) AS country_last_touch,
        FIRST_VALUE(channel RESPECT NULLS) OVER (PARTITION BY WORK_EMAIL ORDER BY HEAP_SESSION_TIME ASC) AS channel_first_touch,
        LAST_VALUE(channel RESPECT NULLS) OVER (PARTITION BY WORK_EMAIL ORDER BY HEAP_SESSION_TIME ASC) AS channel_last_touch,
        FIRST_VALUE(UTM_CAMPAIGN RESPECT NULLS) OVER (PARTITION BY WORK_EMAIL ORDER BY HEAP_SESSION_TIME ASC) AS campaign_first_touch,
        LAST_VALUE(UTM_CAMPAIGN RESPECT NULLS) OVER (PARTITION BY WORK_EMAIL ORDER BY HEAP_SESSION_TIME ASC) AS campaign_last_touch,
        FIRST_VALUE(UTM_CONTENT RESPECT NULLS) OVER (PARTITION BY WORK_EMAIL ORDER BY HEAP_SESSION_TIME ASC) AS ad_first_touch,
        LAST_VALUE(UTM_CONTENT RESPECT NULLS) OVER (PARTITION BY WORK_EMAIL ORDER BY HEAP_SESSION_TIME ASC) AS ad_last_touch
    FROM other_cleaned),

final AS(
    SELECT DISTINCT
        WORK_EMAIL,
        TIME_OF_SUBMISSION,
        country_first_touch,
        country_last_touch,
        channel_first_touch,
        channel_last_touch,
        campaign_first_touch,
        campaign_last_touch,
        ad_first_touch,
        ad_last_touch
    FROM attribution_added)

SELECT *
FROM final