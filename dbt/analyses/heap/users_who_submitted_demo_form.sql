{{ config({
    "schema": "heap",
    "tags": ["attribution_model"]
  }) }}

with unions as (
    select
        user_id,
        time as time_of_submission,
        lower(coalesce(work_email, work_mail, work_mail_2, work_mail_3, work_emailx)) as work_email
    from --heap_raw.heap.website_submit_book_a_demo
        {{ source('heap','website_submit_book_a_demo') }}
    union all
    select
        user_id,
        time as time_of_submission,
        lower(coalesce(work_email, work_mail, work_mail_2, work_mail_3, work_emailx)) as work_email
    from --heap_raw.heap.website_submit_book_a_demo_v2
        {{ source('heap','website_submit_book_a_demo_v2') }}
    union all
    select
        user_id,
        time as time_of_submission,
        lower(work_mail) as work_email --quick fix DR-3371 ticket
        --lower(coalesce(work_email, work_mail)) as work_email
    from --heap_raw.heap.website_click_demo_request_continue_1
        {{ source('heap','website_click_demo_request_continue_1') }}
    union all
    select
        user_id,
        time as time_of_submission,
        lower(work_email) as work_email
    from --heap_raw.heap.submit_request_a_demo
        {{ source('heap','submit_request_a_demo') }}
    union all
    select
        user_id,
        time as time_of_submission,
        lower(coalesce(work_email, work_mail, work_mail_2, work_mail_3, work_emailx)) as work_email
    from --heap_raw.heap.website_submit_book_a_demo_get_domain
        {{ source('heap','website_submit_book_a_demo_get_domain') }}
    union all
    select
        user_id,
        time as time_of_submission,
        lower(work_email) as work_email
    from --heap_raw.heap.demo_form_submission_main
        {{ source('heap','demo_form_submission_main') }}
    union all
    select
        user_id,
        time as time_of_submission,
        lower(work_email) as work_email
    from --heap_raw.heap.demo_form_submission_experiment
        {{ source('heap','demo_form_submission_experiment') }}
    union all
    select
        user_id,
        time as time_of_submission,
        lower(work_email) as work_email
    from --heap_raw.heap.demo_form_submission_partners
        {{ source('heap','demo_form_submission_partners') }}
    union all
    select
        user_id,
        time as time_of_submission,
        lower(coalesce(work_email, work_mail, work_mail_2, work_mail_3, work_emailx)) as work_email
    from --heap_raw.heap.website_submit_book_a_demo_getv2
        {{ source('heap','website_submit_book_a_demo_getv2') }}
    union all
    select
        user_id,
        time as time_of_submission,
        lower(coalesce(work_email, work_mail, work_mail_2, work_mail_3, work_emailx)) as work_email
    from --heap_raw.heap.website_submit_book_a_demo_getv5
        {{ source('heap','website_submit_book_a_demo_getv5') }}
    union all
    select
        user_id,
        time as time_of_submission,
        lower(coalesce(work_email, work_mail, work_mail_2, work_mail_3, work_emailx)) as work_email
    from --heap_raw.heap.web_form_request_a_demo_book_a_demo_combo
        {{ source('heap','web_form_request_a_demo_book_a_demo_combo') }}
),

first_dedups as (
    select
        user_id,
        time_of_submission,
        work_email,
        row_number() over (partition by user_id order by time_of_submission) as submission_per_user
    from unions
    where work_email is not null
),

second_dedups as (
    select
        user_id,
        time_of_submission,
        work_email
    from first_dedups
    where submission_per_user = 1
),

last_dedups as (
    select
        user_id,
        time_of_submission,
        work_email,
        row_number() over (partition by lower(trim(work_email)) order by time_of_submission) as submission_per_user
    from second_dedups
)

select
    user_id,
    time_of_submission,
    work_email
from last_dedups
where submission_per_user = 1
