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

WITH BASE AS (
    select
        heap_user_id,
        HEAP_SESSION_TIME,
        country,
        CHANNEL,
        UTM_CAMPAIGN,
        UTM_CONTENT
--     array_agg(channel) WITHIN GROUP (order by heap_session_time::timestamp asc)  channel_array,
--     array_agg(heap_session_time) WITHIN GROUP (order by heap_session_time::timestamp asc) channel_time_array,
--     array_agg(utm_campaign) WITHIN GROUP (order by heap_session_time::timestamp asc) campaign_array,
--     array_agg(utm_content) WITHIN GROUP (order by heap_session_time::timestamp asc) ad_array
--FROM TRANSFORMATION.DBT_HEAP.BASE_SESSIONS
from {{ref('base_sessions')}}
--from DEV_TRANSFORMATION.DBT_HEAP.BASE_SESSIONS
),

channel_array AS (
    SELECT
        heap_user_id,
        array_agg(channel) WITHIN GROUP (ORDER BY HEAP_SESSION_TIME::timestamp ASC) channel_array
    FROM base
    GROUP BY 1
    ),

other_check AS (
    SELECT
        HEAP_USER_ID,
        CASE
            WHEN array_size(ARRAY_REMOVE_JS(channel_array,'other'::variant)) > 0
            THEN 'not_only_other'
            ELSE 'only_other'
        END AS other_check
    FROM channel_array),

other_cleaned AS(
    SELECT
        HEAP_USER_ID,
        HEAP_SESSION_TIME,
        country,
        CHANNEL,
        UTM_CAMPAIGN,
        UTM_CONTENT,
        row_number() OVER (PARTITION BY HEAP_USER_ID ORDER BY HEAP_SESSION_TIME ASC) order_of_sessions
    FROM (
    SELECT *,
           CASE WHEN other_check = 'not_only_other' AND channel = 'other'
               THEN 'to_be_removed'
            ELSE 'to_stay'
            END AS other_removal
    FROM base
    JOIN other_check USING (heap_user_id))
    WHERE other_removal = 'to_stay'),

attribution_added AS(
    SELECT
        *,
        FIRST_VALUE(country RESPECT NULLS) OVER (PARTITION BY HEAP_USER_ID ORDER BY HEAP_SESSION_TIME ASC) AS country_first_touch,
        LAST_VALUE(country RESPECT NULLS) OVER (PARTITION BY HEAP_USER_ID ORDER BY HEAP_SESSION_TIME ASC) AS country_last_touch,
        FIRST_VALUE(HEAP_SESSION_TIME RESPECT NULLS) OVER (PARTITION BY HEAP_USER_ID ORDER BY HEAP_SESSION_TIME ASC) AS time_first_touch,
        LAST_VALUE(HEAP_SESSION_TIME RESPECT NULLS) OVER (PARTITION BY HEAP_USER_ID ORDER BY HEAP_SESSION_TIME ASC) AS time_last_touch,
        FIRST_VALUE(channel RESPECT NULLS) OVER (PARTITION BY HEAP_USER_ID ORDER BY HEAP_SESSION_TIME ASC) AS channel_first_touch,
        LAST_VALUE(channel RESPECT NULLS) OVER (PARTITION BY HEAP_USER_ID ORDER BY HEAP_SESSION_TIME ASC) AS channel_last_touch,
        FIRST_VALUE(UTM_CAMPAIGN RESPECT NULLS) OVER (PARTITION BY HEAP_USER_ID ORDER BY HEAP_SESSION_TIME ASC) AS campaign_first_touch,
        LAST_VALUE(UTM_CAMPAIGN RESPECT NULLS) OVER (PARTITION BY HEAP_USER_ID ORDER BY HEAP_SESSION_TIME ASC) AS campaign_last_touch,
        FIRST_VALUE(UTM_CONTENT RESPECT NULLS) OVER (PARTITION BY HEAP_USER_ID ORDER BY HEAP_SESSION_TIME ASC) AS ad_first_touch,
        LAST_VALUE(UTM_CONTENT RESPECT NULLS) OVER (PARTITION BY HEAP_USER_ID ORDER BY HEAP_SESSION_TIME ASC) AS ad_last_touch
    FROM other_cleaned),

final AS(
    SELECT DISTINCT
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
    FROM attribution_added)

SELECT *
FROM final

