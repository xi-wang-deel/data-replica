-- int_amplitude_account_user_events

{{ config(
   materialized = 'incremental',
   unique_key = 'unique_key',
   transient = false,
   on_schema_change='append_new_columns',
   schema = 'marketing',
   tags = ['salesforce']
 )
}}

{% set ungated_growth_tool_events = {
    'Hris Calculator - Calculate': 'ungated_hris_calculator',
    'Eor Vs Entity Calculator - Calculate': 'ungated_eor_vs_entity_calculator',
    'Employee Cost Calculator v2 - Calculate': 'ungated_employee_cost_calculator',
    'Benefits Tool - View Benefits': 'ungated_benefits',
    'Take Home Calculator - Calculate': 'ungated_take_home_pay_calculator',
    'Salary Insights - Search': 'ungated_salary_insights',
    'EOR Comparison tool - Compare': 'ungated_eor_comparison_tool',
    'Misclassification Quiz - Results': 'ungated_misclassification_quiz'
} %}

-- Importing CTEs
with account_users as (
    select * from {{ ref('int_account_users') }}
),

marketing_programs as (
    select * from {{ ref('int_marketing_programs') }}
    where marketing_team = 'paid'
),

marketing_campaigns as (
    select * from {{ ref('int_tmp_marketing_campaigns') }}
    where
        marketing_team = 'paid'
        and primary_product_code != 'no_primary_product_attributed'
        -- only campaigns with names that not numeric and can have product codes
        and try_to_numeric(campaign_name) is null
),

keyword_product_category_mapping as (
    select * from {{ ref('stg_google_sheets_deel__search_keywords_product_code_mapping') }}
    where primary_product_code != 'other'
),

growth_tools_product_mapping as (
    select * from {{ ref('growth_tools_primary_product_mapping') }}
),

amplitude_events as (
    select
        ae.user_id,
        ae.event_at,
        ae.event_type,
        ae.page_url,
        ae.page_path,
        ae.page_product,
        ae.page_title,
        ae.page_url_query,
        ae.is_deel_internal,
        ae.payroll_product,
        au.account_user_id,
        greatest_ignore_nulls(ae.event_at, au.account_user_created_at) as last_modified_at
    from {{ ref('int_amplitude_events') }} as ae
        inner join account_users as au
            on ae.user_id = au.deel_user_id
    where
        ae.user_id is not null
        and ae.event_type in (
            'Page View', 'Payroll Activation - Finish Payroll Activation',
            {% for key in ungated_growth_tool_events.keys() %}
                '{{ key }}'
                {% if not loop.last %}, {% endif %}
            {% endfor %}
        )
        and ae.event_at::date >= '2025-03-10'
    {% if is_incremental() %}
        and last_modified_at > dateadd('day', -1, (select max(event_at)::date from {{ this }})) -- noqa
    {% endif %}
    group by all
),

-- Use amplitude_sessions for ad click event as it is cleaner for UTMs
amplitude_sessions as (
    select
        ams.session_started_at as event_at,
        ams.session_id::varchar || ' | ' || ams.device_id as session_join_key,
        ams.utm_campaign,
        ams.utm_source,
        ams.utm_content,
        ams.utm_term,
        {{ dbt_utils.generate_surrogate_key(['ams.utm_medium', 'false', 'false']) }} as marketing_program_unique_key,
        au.account_user_id,
        greatest_ignore_nulls(ams.session_started_at, au.account_user_created_at) as last_modified_at
    from {{ ref('int_amplitude_sessions') }} as ams
        inner join account_users as au
            on session_join_key = au.account_user_session_join_key
    where
        ams.session_started_at::date >= '2025-03-10'
        and ams.utm_campaign is not null
    {% if is_incremental() %}
        and last_modified_at > dateadd('day', -1, (select max(event_at)::date from {{ this }})) -- noqa
    {% endif %}
),

-- Mapping of events
page_view_events as (
    select
        account_user_id,
        case
            when page_path like '%/pricing%' then 'pricing'
            when page_path like '%/blog%' then 'blog'
            when page_path like '%/case-studies%' then 'case_study'
        end as event_category,
        'page_viewed' as event_action,
        event_at::date as event_date,
        event_at,
        page_url as event_label,
        null as event_override_attribute,
        null as event_host,
        event_category as event_asset,
        page_product as event_products_of_interest,
        last_modified_at
    from amplitude_events
    where
        event_type = 'Page View'
        and event_category is not null
),

ungated_content_events as (
    select
        ae.account_user_id,
        case
            {% for event_type, growth_tool in ungated_growth_tool_events.items() %}
                when ae.event_type = '{{ event_type }}' then '{{ growth_tool }}'
            {% endfor %}
        end as event_category,
        'content_accessed' as event_action,
        ae.event_at::date as event_date,
        min(ae.event_at) as event_at, -- get at day level
        ae.page_title as event_label,
        null as event_override_attribute,
        null as event_host,
        null as event_asset,
        gtpm.primary_product_codes as event_products_of_interest,
        ae.last_modified_at
    from amplitude_events as ae
        inner join growth_tools_product_mapping as gtpm
            on replace(event_category, 'ungated_', '') = gtpm.growth_tool_name
    where
        ae.page_url_query = 'ref=app' -- flag specific to ungated content
        and event_category is not null
    group by all
),

product_signup_events as (
    select
        account_user_id,
        'payroll_product_self_sign_up' as event_category,
        'signup_completed' as event_action,
        event_at::date as event_date,
        min(event_at) as event_at, -- get at day level
        page_title as event_label,
        null as event_override_attribute,
        null as event_host,
        event_category as event_asset,
        case
            when payroll_product = 'US Payroll' then 'usp'
            when payroll_product in ('Global Payroll', 'Payroll Connect') then 'gp'
        end as event_products_of_interest,
        last_modified_at
    from amplitude_events
    where
        event_type = 'Payroll Activation - Finish Payroll Activation'
        and is_deel_internal = false
        and payroll_product is not null
    group by all
),

paid_ad_click_events as (
    select
        ams.account_user_id,
        'conversion' as event_category,
        'ad_clicked' as event_action,
        ams.event_at::date as event_date,
        ams.event_at,
        ams.utm_campaign as event_label,
        null as event_override_attribute,
        null as event_host,
        ams.utm_campaign as event_asset,
        -- checking at keyword -> campaign level
        coalesce(kpcm.primary_product_code, mc.primary_product_code) as event_products_of_interest,
        ams.last_modified_at
    from amplitude_sessions as ams
        inner join marketing_programs as mp
            on ams.marketing_program_unique_key = mp.unique_key
        left join keyword_product_category_mapping as kpcm
            on ams.utm_term = kpcm.keyword
        left join marketing_campaigns as mc
            on
                ams.utm_campaign = mc.campaign_join_key
                and ams.utm_source = mc.utm_source
),

all_events_unioned as (
    select * from page_view_events

    union all

    select * from paid_ad_click_events

    union all

    select * from ungated_content_events

    union all

    select * from product_signup_events
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['account_user_id', 'event_action', 'event_category', 'event_label', 'event_at']
        ) }} as unique_key,
        *
    from all_events_unioned
)

select * from final
