{{config({
    "schema": "heap",
    "tags": ["attribution_model"]
  })
}}

SELECT
    USER_ID,
    time_of_submission,
    work_email
FROM (
    SELECT
        USER_ID,
        time_of_submission,
        work_email,
        row_number() over (PARTITION BY lower(trim(work_email)) ORDER BY time_of_submission) as submission_per_user
    FROM (
        SELECT
            user_id,
            TIME as time_of_submission,
            COALESCE(WORK_EMAIL,WORK_MAIL,WORK_MAIL_2,WORK_MAIL_3,WORK_EMAILX) as work_email,
            row_number() over (PARTITION BY user_id ORDER BY TIME) as submission_per_user
        FROM {{source('heap','event')}}
        WHERE EVENT_NAME IN ('website_submit_book_a_demo','website_submit_book_a_demo_v2','website_click_demo_request_continue_1','submit_request_a_demo','website_submit_book_a_demo_get_domain')
            OR (EVENT_NAME IN ('website_submit_book_a_demo_getv2') AND WORK_EMAILX IS NOT NULL)
        ORDER BY SESSION_TIME DESC) dedups
    WHERE work_email IS NOT NULL
        AND submission_per_user = 1) dedups_2
WHERE submission_per_user = 1