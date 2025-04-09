-- int_account_users_enriched

{{ config(
   materialized = 'table',
   schema = 'marketing',
   tags = ['salesforce']
 )
}}


with account_users as (
    select * from {{ ref('int_account_users') }}
),

property_assignments as (
    select * from {{ ref('int_account_user_property_assignment') }}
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

last_marketing_qualified_record as (
    select
        account_user_id,
        -- create history of events at user level
        listagg(property_event_history, ', ')  as account_user_event_history,
        -- get last marketing_qualified Date & Reason for each user
        max(property_assigned_at) as account_user_last_marketing_qualified_at,
        max_by(property_value, property_assigned_at) as account_user_last_marketing_qualified_reason
    from property_assignments
    where property = 'marketing_qualified_reason'
    group by 1
),

last_revenue_date as (
    select
        au.*,
        -- last revenue date before account user creation
        max(rbd.revenue_date) as max_account_revenue_date
    from account_users as au
        left join revenue_by_date as rbd
            on au.account_id = rbd.account_id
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
        ) as account_user_type,
        lmq.account_user_last_marketing_qualified_reason,
        lmq.account_user_event_history,

        -- Timestamps
        lmq.account_user_last_marketing_qualified_at
        
    from last_revenue_date as lrd
        left join last_marketing_qualified_record as lmq
            on lrd.account_user_id = lmq.account_user_id
)

select * from final
