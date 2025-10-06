-- stg_amplitude__events

{{ config(
    materialized = 'view',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

{% set organic_referrer_channels = ('%chatgpt%', '%perplexity%', '%mistral%', '%gemini%', '%google%', '%bing%', '%yahoo%', '%duckduckgo%') %}

with source as (
    select *
    from {{ source('amplitude', 'events_100002313') }}
    where uuid is not null  -- 2 id's null on 2024-09-28
),

final as (
    select
        -- IDs
        uuid as event_uuid,
        amplitude_id,
        device_id,
        session_id,
        event_properties['profile_uuid'] as profile_uuid,
        event_properties['profile_id'] as profile_id,
        user_properties['CONTRACTOR'] as contractor_profile_uuid,
        user_properties['CLIENT'] as client_profile_uuid,
        user_properties['EMPLOYEE'] as employee_profile_uuid,
        user_properties['DIRECT_EMPLOYEE'] as direct_employee_profile_uuid,
        user_properties['HRIS_DIRECT_EMPLOYEE'] as hris_employee_profile_uuid,
        user_properties['PEO_EMPLOYEE'] as peo_employee_profile_uuid,
        -- remove the @ from the user_id, casting to int from varchar
        -- replace(user_id, '@', '') as user_id,
        user_id as user_uuid,
        replace(user_properties['deel_user_id'], '@') as user_id,
        user_properties['organization_uuid'] as organization_uuid,
        event_properties['entity_id']::varchar as entity_id,
        event_properties['optimizely_experiment_id']::varchar as optimizely_experiment_id,
        event_properties['optimizely_variation_id']::varchar as optimizely_variation_id,
        event_properties['report_id']::varchar as report_id,
        event_properties['dashboard_id']::varchar as dashboard_id,

        -- Strings
        country,
        region,
        city,
        event_type,
        event_properties['event_category']::varchar as event_category,
        event_properties['page_domain']::varchar as page_domain,
        event_properties['page_location']::varchar as page_location,
        event_properties['page_path']::varchar as page_path,
        event_properties['page_url']::varchar as page_url,
        event_properties['page_title']::varchar as page_title,
        parse_url(page_url):query::varchar as page_url_query,
        event_properties['contract_type']::varchar as contract_type,
        event_properties['contract_oid']::varchar as contract_oid,
        event_properties['ending_type']::varchar as ending_type,
        event_properties['ending_reason']::varchar as ending_reason,
        event_properties['ending_reason_detail']::varchar as ending_reason_detail,
        event_properties['zendesk_ticket_id']::varchar as zendesk_ticket_id,
        event_properties['response_value']::varchar as response_value,
        event_properties['agent_name']::varchar as agent_name,
        event_properties['agent_id']::varchar as agent_id,
        event_properties['agent_email']::varchar as agent_email,
        event_properties['prompt_id']::varchar as prompt_type,
        event_properties['prompt']::varchar as prompt,
        event_properties['category']::varchar as category,
        event_properties['event_area']::varchar as event_area,
        event_properties['event_action']::varchar as event_action,
        event_properties['session_id']::varchar as _session_id,
        event_properties['product']::varchar as product,
        event_properties['event_product']::varchar as event_product,
        event_properties['slide_name']::varchar as slide_name,
        event_properties['article_name']::varchar as article_name,
        event_properties['organization_id']::varchar as organization_id,
        event_properties['feature']::varchar as feature,
        event_properties['product_key']::varchar as product_key,
        event_properties['widget_name']::varchar as widget_name,
        event_properties['menu_button']::varchar as menu_button,
        -- the cta name property is used to describe different instances (call to actions_ of the same event
        event_properties['cta_name']::varchar as cta_name,
        to_timestamp_ntz(event_properties['csm_call_time']::text) as csm_call_time,
        event_properties['upsell_product']::varchar as upsell_product,
        event_properties['campaign_name']::varchar as campaign_name,
        event_properties['details']::varchar as details,
        event_properties['type_of_worker']::varchar as type_of_worker,
        user_properties['referrer']::varchar as referrer,
        user_properties['account']::varchar as account_type,
        event_properties['report_name']::varchar as report_name,
        -- remove [] and replace the commas with semicolons
        nullif(translate(event_properties['page_product']::varchar, ',[]"', ';'), '') as page_product,
        -- mapping referral traffic
        iff(
            page_domain = 'www.deel.com' and event_type = 'Page View'
            and referrer ilike any {{ organic_referrer_channels }}, 'organic', null
        ) as organic_medium,
        case
            {% for organic_referrer_channel in organic_referrer_channels %}
                when
                    page_domain = 'www.deel.com' and event_type = 'Page View' and referrer ilike '{{ organic_referrer_channel }}'
                    then replace('{{ organic_referrer_channel }}', '%', '')
            {% endfor %}
            when referrer is null then 'direct'
        end as organic_source,
        -- fallback to the referral traffic if utms are null
        lower(coalesce(replace(parse_url(page_url, 1):parameters:utm_source::string, '%20', ' '), organic_source)) as utm_source,
        lower(coalesce(replace(parse_url(page_url, 1):parameters:utm_medium::string, '%20', ' '), organic_medium)) as utm_medium,
        lower(replace(parse_url(page_url, 1):parameters:utm_campaign::string, '%20', ' ')) as utm_campaign,
        lower(replace(parse_url(page_url, 1):parameters:utm_content::string, '%20', ' ')) as utm_content,
        lower(replace(parse_url(page_url, 1):parameters:utm_term::string, '%20', ' ')) as utm_term,
        lower(replace(parse_url(page_url, 1):parameters:utm_place::string, '%20', ' ')) as utm_place,
        event_properties['payroll_product']::varchar as payroll_product,
        event_properties['optimizely_experiment_name']::varchar as optimizely_experiment_name,
        event_properties['optimizely_variation_name']::varchar as optimizely_variation_name,

        -- Booleans
        try_cast(event_properties['deel_internal']::varchar as boolean) as is_deel_internal,
        try_cast(event_properties['product_adopted']::varchar as boolean) as is_product_adopted,

        -- Timestamps
        event_time as event_at,
        client_event_time as client_event_at,
        *
    from source
)

select * from final
