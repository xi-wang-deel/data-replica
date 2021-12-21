{{config({
    "schema": "heap",
    "tags": ["attribution_model"]
  })
}}

select
    user_id,
    time_of_submission,
    work_email
from (
    select
        user_id,
        time_of_submission,
        work_email,
        row_number() over (partition by lower(trim(work_email)) order by time_of_submission) as submission_per_user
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
                row_number() over (partition by user_id order by time_of_submission) as submission_per_user
            from(
                select
                    user_id,
                    time as time_of_submission,
                    lower(coalesce(work_email,work_mail,work_mail_2,work_mail_3,work_emailx)) as work_email
                from {{source('heap','website_submit_book_a_demo')}}
                union all
                select
                    user_id,
                    time as time_of_submission,
                    lower(coalesce(work_email,work_mail,work_mail_2,work_mail_3,work_emailx)) as work_email
                from {{source('heap','website_submit_book_a_demo_v2')}}
                union all
                select
                    user_id,
                    time as time_of_submission,
                    lower(coalesce(work_email,work_mail)) as work_email
                from {{source('heap','website_click_demo_request_continue_1')}}
                union all
                select
                    user_id,
                    time as time_of_submission,
                    lower(work_email) as work_email
                from {{source('heap','submit_request_a_demo')}}
                union all
                select
                    user_id,
                    time as time_of_submission,
                    lower(coalesce(work_email,work_mail,work_mail_2,work_mail_3,work_emailx)) as work_email
                from {{source('heap','website_submit_book_a_demo_get_domain')}}
                union all
                select
                    user_id,
                    time as time_of_submission,
                    lower(work_email) as work_email
                from {{source('heap','demo_form_submission_main')}}
                union all
                select
                    user_id,
                    time as time_of_submission,
                    lower(work_email) as work_email
                from {{source('heap','demo_form_submission_partners')}}
                union all
                select
                    user_id,
                    time as time_of_submission,
                    lower(coalesce(work_email,work_mail,work_mail_2,work_mail_3,work_emailx)) as work_email
                from {{source('heap','website_submit_book_a_demo_getv2')}}
                union all
                select
                    user_id,
                    time as time_of_submission,
                    lower(work_email_xoxo) as work_email
                from {{source('heap','website_submit_book_a_demo_getv5')}}
                ) unions
        where work_email is not null) dedups
    where submission_per_user = 1) dedups_2)
where submission_per_user = 1
