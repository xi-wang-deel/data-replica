-- fact_growth_leads.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product_growth',
    tags = ['bi_daily']
) }}

with submissions as ( -- first form submission per email and lead source

    select
        form_submission_id,
        hubspot_id as hubspot_contact_id,
        email as lead_email,
        lead_source_detail,
        lead_source_detail_v2,

        -- fallback to lead_source_detail_v2 if original is null or default
        iff(lead_source_detail is null or lead_source_detail = 'standard', lead_source_detail_v2, lead_source_detail) as lead_source_detail_filled,

        -- map lead source detail to standardized lead source
        case
            when lead_source_detail_filled in ('misclassification quiz', 'growth-tools') then 'Misclassification Assessment'
            when lead_source_detail_filled = 'leadsourcedetails' then 'Employee Cost Calculator'
            when lead_source_detail_filled = 'take home calculator' then 'Take Home Pay Calculator'
            when lead_source_detail_filled = 'hris calculator' then 'HRIS Calculator'
            when lead_source_detail_filled = 'eor vs entity' then 'EOR vs Entity Calculator'
            when lead_source_detail_filled = 'benefits tool' then 'Global Benefits Tool'
            when lead_source_detail_filled = 'salary insights' then 'Salary Insights Tool'
            when lead_source_detail_filled = 'eor comparison' then 'Global Employment Comparison'
            when lead_source_detail_filled in ('ai_chatbot_v1', 'ai_chatbot_v2') then 'AI Chatbot'
            when lead_source_detail_filled in ('employee cost calculator') then 'Employee Cost Calculator'
            else lead_source_detail_filled
        end as lead_source,
        case
            when lead_source_detail_filled in ('ai_chatbot_v1', 'ai_chatbot_v2') then 'AI Lead Gen Chatbots'
            else 'Growth Tools'
        end as lead_category,
        event_label,
        page_path,
        page_url,
        event_at as form_submitted_at
    from {{ ref('int_hubspot_form_submission_events') }}
    where
        lead_source_detail_filled in (
            'misclassification quiz', 'growth-tools',
            'take home calculator', 'leadsourcedetails',
            'benefits tool', 'hris calculator',
            'eor vs entity', 'salary insights',
            'eor comparison', 'ai_chatbot_v1', 'ai_chatbot_v2',
            'employee cost calculator'
        )
        and email is not null
        and not page_url like any ('%localhost%', '%growth.deel.training%') -- exclude internal and test URLs
        and not email like any ('%deel.com%', '%letsdeel.co%', '%deel.wtf%')  -- exclude internal and test emails
    qualify row_number() over (partition by email, lead_source_detail_filled order by event_at) = 1

),

final as (

    select
        form_submission_id,
        hubspot_contact_id,
        lead_category,
        lead_email,
        lead_source,
        lead_source_detail_filled,
        lead_source_detail,
        lead_source_detail_v2,
        event_label,
        page_path,
        page_url,
        form_submitted_at
    from submissions

)

select *
from final
