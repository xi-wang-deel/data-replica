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

funnel_type_mapping_fallback as (
    select * from {{ ref('gated_content_funnel_type_mapping') }}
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
        fs.email,
        fs.funnel_type,
        fs.utm_medium,
        fs.utm_source,
        fs.page_url,
        fs.page_path,
        regexp_substr(fs.page_path, '.([^/]+)/?$') as content_name,
        fs.page_host,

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
        c.page_url,
        c.page_path,
        c.page_host,
        c.lead_source_detail,
        c.email,
        c.content_name,
        -- for gated content pieces, the funnel type is not available in the form submission data as not set in CMS
        coalesce(c.funnel_type, mf.funnel_type) as content_funnel_type,
        case
            when f.form_name like '%demo%' and c.utm_medium = 'sdr' then 'sdr_demo'
            when f.form_name like '%demo%' and c.utm_source = 'linkedin' and c.page_host = 'www.linkedin.com' then 'linkedin_demo'
            when f.form_name like any ('%demo%', '%deel immigration%') then 'demo'
            when f.form_name = 'partners form' then 'partner'
            when f.form_name like '%download%' and content_funnel_type in ('bofu', 'mofu', 'tofu') then content_funnel_type
        end as event_category,
        case
            when event_category in ('bofu', 'mofu', 'tofu') then 'content_downloaded'
            when event_category in ('demo', 'sdr_demo', 'linkedin_demo', 'partner') then 'form_submitted'
        end as event_action,
        iff(event_category in ('bofu', 'mofu', 'tofu'), c.content_name, f.form_name) as event_label,

        -- Timestamps
        c.form_submitted_at as event_at
    from cleaned as c
        inner join forms as f
            on c.form_id = f.form_id
        left join funnel_type_mapping_fallback as mf
            on c.content_name = mf.content_name
    where c.is_genuine_form_submission = 1
)

select * from final
