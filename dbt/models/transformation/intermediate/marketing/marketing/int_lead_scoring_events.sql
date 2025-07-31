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

primary_products as (
    select * from {{ ref('stg_seeds_business_units_product_code_mapping') }}
),

revenue as (
    select * from {{ ref('fact_revenues_base') }}
),

revenue_streams as (
    select * from {{ ref('stg_deel_revenue__revenue_streams') }}
),

 -- Extract dates where each account + product had revenue
revenue_by_product_daily as (
    select
        r.account_id,
        r.primary_product_code,
        r.revenue_date
    from revenue as r
        inner join revenue_streams as rs
            on r.revenue_stream_id = rs.revenue_stream_id
    where rs.is_saas
    group by 1, 2, 3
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

events_primary_product_mapped as (
    select
        eu.*,
        coalesce(pp.primary_product_code, 'general') as event_primary_product_code
    from events_unioned as eu
        left join primary_products as pp
            on eu.event_products_of_interest = pp.primary_product_code
),

events_with_revenue_dates as (
    select
        eu.*,
        -- last revenue date before each event at account + product level
        max(rpd.revenue_date) as max_product_revenue_date,
        max(rd.revenue_date) as max_account_revenue_date
    from events_primary_product_mapped as eu
        left join revenue_by_product_daily as rd
            on eu.account_id = rd.account_id
            and rd.revenue_date < eu.event_at::date
        left join revenue_by_product_daily as rpd
            on eu.account_id = rpd.account_id
            and eu.event_primary_product_code = rpd.primary_product_code
            and rpd.revenue_date < eu.event_at::date
    group by all
),

events_scored as (
    select
        ewrd.*,
        datediff('days', ewrd.max_product_revenue_date, ewrd.event_at::date) as last_product_revenue_date_diff,
        datediff('days', ewrd.max_account_revenue_date, ewrd.event_at::date) as last_account_revenue_date_diff,
        case
            -- if the account has no revenue or the last revenue date is more than 180 days ago, it's a new logo
            when last_account_revenue_date_diff > 180 or last_account_revenue_date_diff is null
                then 'new_logo'
            -- for general we can't know the product, so we can't know if it's a cross-sell or expansion
            when last_account_revenue_date_diff <= 180
                and event_primary_product_code = 'general'
                then 'existing_business_general'
            when last_account_revenue_date_diff <= 180
                and (last_product_revenue_date_diff > 180 or last_product_revenue_date_diff is null)
                then 'cross_sell'
            when last_account_revenue_date_diff <= 180
                and last_product_revenue_date_diff <= 180
                then 'expansion'
        end as event_lifecycle_status,
        coalesce(
            iff(last_account_revenue_date_diff <= 180, s.existing_business_event_score, s.event_score),
            0
        ) as event_score,
        mql.marketing_qualified_reason,
        mql.marketing_qualified_reason_group
    from events_with_revenue_dates as ewrd
        inner join scores as s
            on ewrd.event_unique_key = s.unique_key
            -- get the right scores for each event given when it happened
            and ewrd.event_at >= s.dbt_valid_from
            and ewrd.event_at <= coalesce(s.dbt_valid_to, current_timestamp())
        left join mql_reasons as mql
            on ewrd.event_unique_key = mql.unique_key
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
        event_primary_product_code as products_of_interest,
        marketing_qualified_reason,
        marketing_qualified_reason_group,
        event_lifecycle_status,

        -- Numerics
        event_score,

        -- Timestamps
        event_at
        
    from events_scored
    where event_score > 0
)

select * from final
