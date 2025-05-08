-- int_client_intelligence_account_users

{{ config(
   materialized = 'table',
   schema = 'marketing',
   tags = ['salesforce']
 )
}}

-- This model will be deprecated shortly, please refer to int_account_user_enriched for further development

with account_users as (
    select * from {{ ref('int_account_users') }}
),

account_users_enriched as (
    select * from {{ ref('int_account_user_enriched') }}
),

property_assignments as (
    select * from {{ ref('int_account_user_property_assignment') }}
    where property = 'marketing_qualified_reason'
),

events as (
    select * from {{ ref('int_lead_scoring_events') }}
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

-- all the events that users had - whether user is MQLed or not
events_history as (
    select
        account_user_id,
        array_agg(event_payload) as account_user_event_history
    from events
    group by 1
),

-- all products that users had events for
products_of_interest as (
    select
        e.account_user_id,
        array_unique_agg(products.value) as account_user_products_of_interest
    from events as e
        cross join lateral flatten(input => split(e.event_products_of_interest, ';')) as products
    group by 1
),

-- last marketing_qualified Date & Reason and product of interest for each user
last_propery_record as (
    select
        account_user_id,
        max(property_assigned_at) as account_user_last_marketing_qualified_at,
        max_by(property_value, property_assigned_at) as account_user_last_marketing_qualified_reason,
        max_by(products_of_interest, property_assigned_at) as account_user_last_product_of_interest
    from property_assignments
    group by 1
),

last_revenue_date as (
    select
        au.*,
        -- last revenue date before account user creation
        max(rbd.revenue_date) as max_account_revenue_date
    from account_users as au
        left join revenue_by_date as rbd
            on
                au.account_id = rbd.account_id
                and rbd.revenue_date < au.account_user_created_at::date
    group by all
),

final as (
    select
        -- IDs
        lrd.account_user_id,
        {{ dbt_utils.generate_surrogate_key(['lrd.contact_id', 'lrd.lead_id']) }} as prospect_id, -- to simplify the join with the prospects
        lrd.contact_id,
        lrd.lead_id,
        lrd.account_id,
        lrd.has_excluded_email_domain,

        -- Strings
        -- if the account of the user had revenue within 6 months before user's creation, then considered 'existing', otherwise 'new'
        iff(
            datediff('days', lrd.max_account_revenue_date, lrd.account_user_created_at::date) <= 180, 'existing', 'new'
        ) as account_user_lifecycle_status,
        lpr.account_user_last_marketing_qualified_reason,
        -- as converting string till new SF object is created
        array_to_string(eh.account_user_event_history, ', ') as account_user_event_history,
        -- product from last event that triggered MQL, to be pushed to SF
        lpr.account_user_last_product_of_interest,
        poi.account_user_products_of_interest,
        aue.account_user_email,
        aue.first_name_enriched,
        aue.last_name_enriched,
        aue.job_title_enriched,
        aue.management_level_enriched,
        aue.direct_phone_number_enriched,
        aue.mobile_phone_number_enriched,
        aue.department_enriched,
        aue.street_enriched,
        aue.city_enriched,
        aue.state_enriched,
        aue.zip_code_enriched,
        aue.country_enriched,
        aue.linkedin_profile_url_enriched,
        aue.account_website_enriched,
        aue.admin_role_enriched,
        aue.account_user_status,

        -- Timestamps
        lpr.account_user_last_marketing_qualified_at,
        lrd.account_user_created_at

    from last_revenue_date as lrd
        left join last_propery_record as lpr
            on lrd.account_user_id = lpr.account_user_id
        left join events_history as eh
            on lrd.account_user_id = eh.account_user_id
        left join products_of_interest as poi
            on lrd.account_user_id = poi.account_user_id
        left join account_users_enriched as aue
            on lrd.account_user_id = aue.account_user_id
)

select * from final
