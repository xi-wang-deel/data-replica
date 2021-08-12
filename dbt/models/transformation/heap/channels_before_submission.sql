{{config({
    "schema": "heap"
  })
}}

WITH users_who_submitted_demo_from AS(
    SELECT *
    FROM {{ref('users_who_submitted_demo_form')}}
),

base_sessions AS(
    SELECT *
    FROM {{ref('base_sessions')}}
)

SELECT
    user_id,
    work_email,
    time_of_submission,
    array_agg(channel)WITHIN GROUP (order by heap_session_time::timestamp asc) channel_array,
    array_agg(utm_campaign)WITHIN GROUP (order by heap_session_time::timestamp asc) campaign_array,
    array_agg(utm_content)WITHIN GROUP (order by heap_session_time::timestamp asc) ad_array
FROM users_who_submitted_demo_from
JOIN base_sessions ON base_sessions.heap_user_id = users_who_submitted_demo_from.user_id AND users_who_submitted_demo_from.time_of_submission >= base_sessions.heap_session_time
GROUP BY 1,2,3