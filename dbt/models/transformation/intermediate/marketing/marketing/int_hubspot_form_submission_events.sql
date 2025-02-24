-- int_hubspot_form_submission_events

{{
  config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with form_submissions as (
    select * from {{ ref('stg_hubspot_deel__form_submissions') }}
    -- Filter out dirty events from the future, so that they don't throw off max(event_at) in the next step
    where form_submitted_at::date <= current_date
),

form_submissions_to_contacts as (
    select * from {{ ref('stg_hubspot_deel__form_submissions_to_contacts') }}
),

forms as (
    select * from {{ ref('stg_hubspot_deel__forms') }}
),

-- flag genuine form submissions from the updates on submitted forms  
cleaned as (
    select
        -- IDs
        fs.form_submission_id,
        foc.hubspot_id,
        fs.form_id,
        fs.cq_req_id,

        -- Strings
        fs.lead_source_detail,
        fs.funnel_type,
        fs.utm_medium,

        -- Boolean
        -- flag genuine form submissions from the updates on submitted forms- not applied to content downlaads
        iff(
            fs.lead_source_detail != 'gated content' or fs.lead_source_detail is null,
            row_number() over (partition by foc.hubspot_id, fs.form_id, fs.form_submitted_at::date, fs.cq_req_id order by fs.form_submitted_at),
            1
        ) as is_genuine_form_submission,

        -- Timestamps
        fs.form_submitted_at
    from form_submissions as fs
        inner join form_submissions_to_contacts as foc
            on fs.form_submission_id = foc.form_submission_id
),

final as (
    select
        -- IDs
        c.form_submission_id,
        c.hubspot_id,

        -- Strings
        case
            when f.form_name like '%demo%' and c.utm_medium = 'sdr' then 'sdr_demo'
            when f.form_name like '%demo%' then 'demo'
            when f.form_name = 'partners form' then 'partner'
            when c.lead_source_detail = 'gated content' and c.funnel_type in ('bofu', 'mofu', 'tofu') then c.funnel_type
        end as event_category,
        case
            when event_category in ('bofu', 'mofu', 'tofu') then 'content_downloaded'
            when event_category in ('demo', 'sdr_demo', 'partner') then 'form_submitted'
        end as event_action,
        f.form_name as event_label,

        -- Timestamps
        c.form_submitted_at as event_at
    from cleaned as c
        inner join forms as f
            on c.form_id = f.form_id
    where c.is_genuine_form_submission = 1
)

select * from final
