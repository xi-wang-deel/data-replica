-- int_account_user_marketing_qualification

{{ config(
   materialized = 'table',
   schema = 'marketing',
   tags = ['salesforce']
 )
}}

-- The date Snowflake source lead scoring starts from
{% set start_date = '2025-03-10' %}
{% set marketing_qualified_score_threshold = 100 %}
{% set demo_lookback_window = 30 %}
{% set other_lookback_window = 90 %}
{% set attributes =
    ['marketing_qualified_reason', 'marketing_qualified_reason_group', 'event_lifecycle_status', 'event_category', 'event_engagement_level', 'event_host', 'event_asset', 'products_of_interest', 'event_label', 'utm_campaign', 'utm_medium', 'utm_source', 'utm_content', 'utm_term']
%}


with events as (
    select * from {{ ref('int_lead_scoring_events') }}
    where event_at >= '{{ start_date }}'
),

account_users as (
    select * from {{ ref('int_account_users') }}
),

-- Historical contacts and leads who were MQLed before we started Lead Scoring in Snowflake
-- sqlfluff: disable=LT02
marketing_qualified_historical as (
    select
        au.account_user_id,
        cb.sales_ready_at as marketing_qualified_at,
        null as event_list_uploaded_at,
        cb.mql_reason as marketing_qualified_reason,
        cb.mql_reason_details as event_category,
        null as event_host,
        null as event_asset,
        cb.mql_product_category as products_of_interest,
        cb.utm_campaign,
        cb.utm_medium,
        cb.utm_source,
        cb.utm_content,
        cb.utm_term
    from {{ ref('stg_salesforce_deel__contacts_backup') }} as cb
        inner join account_users as au
            on cb.contact_id = au.contact_id
    where
        cb.sales_ready_date < '{{ start_date }}'

    union all

    select
        au.account_user_id,
        lb.sales_ready_at as marketing_qualified_at,
        null as event_list_uploaded_at,
        lb.mql_reason as marketing_qualified_reason,
        lb.mql_reason_details as event_category,
        null as event_host,
        null as event_asset,
        lb.mql_product_category as products_of_interest,
        lb.utm_campaign,
        lb.utm_medium,
        lb.utm_source,
        lb.utm_content,
        lb.utm_term
    from {{ ref('stg_salesforce_deel__leads_backup') }} as lb
        inner join account_users as au
            on lb.lead_id = au.lead_id
    where
        lb.sales_ready_date < '{{ start_date }}'
        and lb.contact_id is null
),
-- sqlfluff: enable=LT02

open_opportunities as (
    select * from {{ ref('stg_salesforce_deel__opportunities_daily') }}
    where
        partition_date >= '2025-03-10' -- scoring starts only from March 2025
        and stage_name not in ('Closed Won', 'Closed Lost', 'Pre-Qualification')
),

events_lookback_window as (
    select
        e.*,
        /* check if the main POC has an open opportunity at the time of the event
           def lookback period to limit past events considered and during which a prospect cannot re-MQLed
        */
        iff(e.marketing_qualified_reason like ('% Demo') and oo.id is null, {{ demo_lookback_window }}, {{ other_lookback_window }}) as lookback_days,
        iff(e.marketing_qualified_reason is not null, e.event_at, null) as valid_reason_at
    from events as e
        left join account_users as au
            on e.account_user_id = au.account_user_id
        left join open_opportunities as oo
            on
                au.contact_id = oo.main_poc_c
                and e.event_at = (oo.partition_date + interval '1 day')
),

with_previous_events as (
    select
        current_event.account_user_id,
        current_event.utm_campaign,
        current_event.utm_medium,
        current_event.utm_source,
        current_event.utm_content,
        current_event.utm_term,
        current_event.event_category,
        current_event.event_engagement_level,
        current_event.event_label,
        current_event.event_host,
        current_event.event_asset,
        current_event.products_of_interest,
        current_event.event_lifecycle_status,
        current_event.event_score,
        current_event.event_at as marketing_qualified_at,
        current_event.event_list_uploaded_at,
        current_event.marketing_qualified_reason,
        current_event.marketing_qualified_reason_group,
        sum(coalesce(previous_events.event_score, 0)) as prev_events_score,
        prev_events_score < {{ marketing_qualified_score_threshold }}
        and (current_event.event_score + prev_events_score) >= {{ marketing_qualified_score_threshold }} as is_mql,
        -- get the most-recent non-NULL reason and event attributes within the window, to be used later
        {% for attribute in attributes %}  -- noqa
            max_by(previous_events.{{ attribute }}, previous_events.valid_reason_at) as qualifying_{{ attribute }},  -- noqa
        {% endfor %}  -- noqa
    from events_lookback_window as current_event
        left join events_lookback_window as previous_events
            on
                current_event.account_user_id = previous_events.account_user_id
                and previous_events.event_at > dateadd(day, -current_event.lookback_days, current_event.event_at)
                and current_event.event_at > previous_events.event_at
    group by all
),

marketing_qualified_current as (
    select
        account_user_id,
        marketing_qualified_at,
        event_list_uploaded_at,
        -- if the last event doesn't have a direct associated marketing_qualified_reason, fallback to the qualifying events attributes
        {% for attribute in attributes %}  -- noqa
            iff(marketing_qualified_reason is null, qualifying_{{ attribute }}, {{ attribute }}) as {{ attribute }},  -- noqa
        {% endfor %}  -- noqa
    from with_previous_events
    -- only records with property assignments
    where
        is_mql = true
        and coalesce(marketing_qualified_reason, qualifying_marketing_qualified_reason) is not null
),

marketing_qualified as (
    select * from marketing_qualified_current

    union by name

    select * from marketing_qualified_historical
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['account_user_id', 'marketing_qualified_at']) }} as unique_key,
        *
    from marketing_qualified
)

select * from final
qualify row_number() over (partition by unique_key order by marketing_qualified_at desc, event_label desc) = 1
