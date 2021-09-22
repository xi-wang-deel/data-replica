{{config({
    "schema": "heap",
    "tags": ["attribution_model"]
  })
}}

select
    USER_ID,
    time_of_submission,
    work_email
from (
    select
        USER_ID,
        time_of_submission,
        work_email,
        row_number() over (PARTITION BY lower(trim(work_email)) ORDER BY time_of_submission) as submission_per_user
    from (
        select
            user_id,
            time_of_submission,
            work_email
        from(
            select
                user_id,
                time_of_submission,
                work_email,
                row_number() over (PARTITION BY user_id ORDER BY time_of_submission) as submission_per_user
            from(
                select
                    user_id,
                    TIME as time_of_submission,
                    COALESCE(WORK_EMAIL,WORK_MAIL,WORK_MAIL_2,WORK_MAIL_3,WORK_EMAILX) as work_email
                from {{source('heap','website_submit_book_a_demo')}}
                union all
                select
                    user_id,
                    TIME as time_of_submission,
                    COALESCE(WORK_EMAIL,WORK_MAIL,WORK_MAIL_2,WORK_MAIL_3,WORK_EMAILX) as work_email
                from {{source('heap','website_submit_book_a_demo_v2')}}
                union all
                select
                    user_id,
                    TIME as time_of_submission,
                    COALESCE(WORK_EMAIL,WORK_MAIL) as work_email
                from {{source('heap','website_click_demo_request_continue_1')}}
                union all
                select
                    user_id,
                    TIME as time_of_submission,
                    WORK_EMAIL as work_email
                from {{source('heap','submit_request_a_demo')}}
                union all
                select
                    user_id,
                    TIME as time_of_submission,
                    COALESCE(WORK_EMAIL,WORK_MAIL,WORK_MAIL_2,WORK_MAIL_3,WORK_EMAILX) as work_email
                from {{source('heap','website_submit_book_a_demo_get_domain')}}
                union all
                select
                    user_id,
                    TIME as time_of_submission,
                    COALESCE(WORK_EMAIL,WORK_MAIL,WORK_MAIL_2,WORK_MAIL_3,WORK_EMAILX) as work_email
                from {{source('heap','website_submit_book_a_demo_getv2')}}) unions
        WHERE work_email IS NOT NULL) dedups
    where submission_per_user = 1) dedups_2)
WHERE submission_per_user = 1
