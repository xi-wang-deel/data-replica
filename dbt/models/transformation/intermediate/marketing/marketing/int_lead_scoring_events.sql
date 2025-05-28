-- int_lead_scoring_events

{{ config(
   materialized = 'table',
   schema = 'marketing',
   tags = ['salesforce']
 )
}}

-- The date scoring is starting from
{% set start_date = '2025-03-10' %}


with account_user_events as (
    select * from {{ ref('int_account_user_events') }}
    where event_at >= '{{ start_date }}'
),

account_product_signals as (
    select * from {{ ref('int_account_product_signals') }}
    where event_at >= '{{ start_date }}'
),

scores as (
    select * from {{ ref('account_user_events_scoring_snapshot') }}
),

mql_reasons as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['event_action', 'event_category', 'event_engagement_level']
        ) }} as unique_key,
        *
    from {{ ref('lead_scoring_mql_reason_mapping') }}
),

revenue as (
    select * from {{ ref('fact_revenues_base') }}
),

revenue_streams as (
    select * from {{ ref('stg_deel_revenue__revenue_streams') }}
),

 -- Extract dates where each account had revenue
revenue_by_date as (
    select
        r.account_id,
        r.revenue_date
    from revenue as r
        inner join revenue_streams as rs
            on r.revenue_stream_id = rs.revenue_stream_id
    where rs.is_saas
    group by 1, 2
),

events_unioned as (
    select
        unique_key,
        account_user_id,
        account_id,
        utm_campaign,
        utm_medium,
        utm_source,
        utm_content,
        utm_term,
        utm_place,
        event_unique_key,
        event_category,
        event_action,
        event_label,
        event_engagement_level,
        event_products_of_interest,
        event_at
    from account_user_events
    
    union
    
    select
        unique_key,
        account_user_id,
        account_id,
        -- UTMs for product signals not important
        null as utm_campaign,
        null as utm_medium,
        null as utm_source,
        null as utm_content,
        null as utm_term,
        null as utm_place,
        event_unique_key,
        event_category,
        event_action,
        event_label,
        event_engagement_level,
        event_products_of_interest,
        event_at
    from account_product_signals
),

events_base as (
    select
        eu.*,
        -- last revenue date before each event
        max(rbd.revenue_date) as max_account_revenue_date
    from events_unioned as eu
        left join revenue_by_date as rbd
            on eu.account_id = rbd.account_id
            and rbd.revenue_date < eu.event_at::date
    group by all
),

events_scored as (
    select
        eb.*,
        iff(
            datediff('days', eb.max_account_revenue_date, eb.event_at::date) <= 180, 'existing', 'new'
        ) as event_lifecycle_status,
        coalesce(
            iff(event_lifecycle_status = 'existing', s.existing_business_event_score, s.event_score), 0
        ) as event_score,
        mql.marketing_qualified_reason,
        mql.marketing_qualified_reason_group
    from events_base as eb
        inner join scores as s
            on eb.event_unique_key = s.unique_key
            -- get the right scores for each event given when it happened
            and eb.event_at >= s.dbt_valid_from
            and eb.event_at <= coalesce(s.dbt_valid_to, current_timestamp())
        left join mql_reasons as mql
            on eb.event_unique_key = mql.unique_key
),

final as (
    select
        -- IDs
        unique_key,
        account_user_id,

        -- Strings
        utm_campaign,
        utm_medium,
        utm_source,
        utm_content,
        utm_term,
        utm_place,
        event_category,
        event_action,
        event_label,
        event_engagement_level,
        event_products_of_interest,
        marketing_qualified_reason,
        marketing_qualified_reason_group,
        event_lifecycle_status,

        -- Numerics
        event_score,

        -- Semi structured
        object_construct(
            'event_at', event_at,
            'event_action', event_action,
            'event_category', event_category,
            'event_engagement_level', event_engagement_level,
            'event_label', event_label,
            'event_score', event_score,
            'event_products_of_interest', event_products_of_interest
        ) as event_payload, -- TODO: remove when we have event history object fully live

        -- Timestamps
        event_at
        
    from events_scored
    where event_score > 0
)

select * from final
