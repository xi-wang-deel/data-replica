-- fact_growth_leads.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product_growth',
    tags = ['bi_daily']
) }}

with submissions as ( -- first form submission on growth pages per user

    select
        form_submission_id,
        hubspot_id,
        page_path,
        page_url,
        event_label,
        event_at as form_submitted_at
    from {{ ref('int_hubspot_form_submission_events') }}
    where
        page_path in ('employee-salary-calculator-redesign', 'misclassification-quiz')
        and page_url not like '%localhost%'
    qualify row_number() over (partition by hubspot_id order by event_at) = 1

),

contacts as (  -- users

    select
        hubspot_id,
        email as contact_email,
        first_url as first_url_visited,
        last_url as last_url_visited
    from {{ ref('stg_hubspot_deel__contacts') }}
    where not email like any ('%deel.com%', '%deel.wtf%') -- exclude internal and test emails

),

final as (

    select
        submissions.form_submission_id,
        submissions.hubspot_id as hubspot_contact_id,
        contacts.contact_email,
        submissions.page_path,
        submissions.page_url,
        contacts.first_url_visited,
        contacts.last_url_visited,
        submissions.event_label,
        submissions.form_submitted_at
    from submissions
        inner join contacts
            on submissions.hubspot_id = contacts.hubspot_id

)


select *
from final
