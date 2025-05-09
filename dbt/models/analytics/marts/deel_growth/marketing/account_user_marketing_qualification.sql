-- account_user_marketing_qualification.sql

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['salesforce']
) }}

with account_users_marketing_qualified as (
    select *
    from {{ ref('int_account_user_property_assignment') }}
    where property = 'marketing_qualified_reason'
),

account_users as (
    select *
    from {{ ref('int_account_users') }}
),

activities as (
    select * from {{ ref('int_salesforce_activities') }}
),

opportunities as (
    select * from {{ ref('int_salesforce_opportunities') }}
),

salesforce_users as (
    select * from {{ ref('stg_salesforce_deel__users') }}
),

mql_enriched as (
    select
        mq.*,
        au.lead_id,
        au.contact_id,
        au.owner_id,
        sus.name in ('Frank Owner', 'SFDC Admin') or au.owner_id is null
        or sus.name like '%Integration%' as is_unrouted,
        row_number() over (partition by mq.account_user_id order by mq.property_assigned_at) as mql_rank

    from
        account_users_marketing_qualified as mq
        left join account_users as au
            on mq.account_user_id = au.account_user_id
        left join salesforce_users as sus
            on au.owner_id = sus.user_id
),

activities_post_mql as (
    select
        me.account_user_id,
        min(a.created_at) as first_sales_activity_at,
        min(case when a.meeting_type = 'Inbound Demo' then a.created_at end) as first_demo_booked_at,
        min(case
            when a.meeting_type = 'Inbound Demo' and a.is_no_show = false and a.activity_date <= current_date
                then a.activity_at
        end) as first_demo_occurred_at,
        min_by(a.activity_owner_id, a.created_at) as first_activity_owner_id
    from mql_enriched as me
        left join activities as a
            on
                me.account_user_id = a.account_user_id
                and me.property_assigned_at < a.created_at
                and a.created_at < me.property_assigned_at + interval '90 days'
                and a.activity_owner_role in ('SDR', 'Solutions Consultant', 'AE', 'GWC')
    group by 1
),

activities_pre_mql as (
    select
        au.account_user_id,
        min(a.created_at) as first_sales_activity_at,
        min(case when a.meeting_type = 'Inbound Demo' then a.created_at end) as first_demo_booked_at,
        min(case
            when a.meeting_type = 'Inbound Demo' and a.is_no_show = false and a.activity_date <= current_date
                then a.activity_at
        end) as first_demo_occurred_at,
        min_by(a.activity_owner_id, a.created_at) as first_activity_owner_id
    from
        account_users as au
        left join mql_enriched as me
            on
                au.account_user_id = me.account_user_id
                and me.mql_rank = 1
        left join activities as a
            on
                au.account_user_id = a.account_user_id
                and a.created_at between au.account_user_created_at and coalesce(me.property_assigned_at, current_timestamp)
                and a.activity_owner_role in ('SDR', 'Solutions Consultant', 'AE', 'GWC')
    group by 1
),

opportunities_post_mql as (
    select
        me.account_user_id,
        min(o.sales_qualified_date) as sales_qualified_date,
        min(case
            when o.qualifying_source_category = 'Marketing Influenced'
                then o.sales_qualified_date
        end) as sales_qualified_marketing_influenced_date,
        min(case when o.qualifying_horseman = 'Marketing' then o.sales_qualified_date end) as sales_qualified_marketing_direct_date,
        min(o.opportunity_won_date) as opportunity_won_date,
        min(case when o.opportunity_type_gtm = 'cross-sell' then o.sales_qualified_date end) as opportunity_cross_sell_sales_qualified_date,
        min(case when o.stage_name = 'Unqualified' then o.opportunity_close_date end) as unqualified_date
    from
        mql_enriched as me
        inner join opportunities as o
            on
                me.contact_id = o.opportunity_main_poc_contact_id
                and (
                    datediff(days, me.property_assigned_at, o.sales_qualified_date) between 0 and 90
                    or o.stage_name = 'Unqualified'
                )
    group by 1
),

opportunities_pre_mql as (
    select
        au.account_user_id,
        min(o.sales_qualified_date) as sales_qualified_date,
        min(case
            when o.qualifying_source_category = 'Marketing Influenced'
                then o.sales_qualified_date
        end) as sales_qualified_marketing_influenced_date,
        min(case when o.qualifying_horseman = 'Marketing' then o.sales_qualified_date end) as sales_qualified_marketing_direct_date,
        min(o.opportunity_won_date) as opportunity_won_date,
        min(case when o.opportunity_type_gtm = 'cross_sell' then o.sales_qualified_date end) as opportunity_cross_sell_sales_qualified_date,
        min(case when o.stage_name = 'Unqualified' then o.opportunity_close_date end) as unqualified_date
    from
        account_users as au
        left join mql_enriched as me
            on
                au.account_user_id = me.account_user_id
                and me.mql_rank = 1
        inner join opportunities as o
            on
                au.contact_id = o.opportunity_main_poc_contact_id
                and (
                    o.sales_qualified_date between au.account_user_created_at and coalesce(me.property_assigned_at, current_timestamp)
                    or o.stage_name = 'Unqualified'
                )
    group by 1
),

post_mql as (
    select
        -- IDs
        au.account_user_id,
        me.owner_id,
        ad.first_activity_owner_id,

        -- Strings
        me.event_lifecycle_status as lifecycle_status,
        me.products_of_interest,
        me.property_value as marketing_qualified_reason,
        me.property_event_payload as marketing_qualified_reason_details,
        me.event_category as qualifying_event_category,
        me.event_label as qualifying_event_label,

        -- Booleans
        me.is_unrouted,

        -- Dates
        od.sales_qualified_date,
        od.sales_qualified_marketing_direct_date,
        od.sales_qualified_marketing_influenced_date,
        od.opportunity_won_date,
        od.opportunity_cross_sell_sales_qualified_date,
        od.unqualified_date,

        -- Timestamps
        me.property_assigned_at as marketing_qualified_at,
        ad.first_sales_activity_at,
        ad.first_demo_booked_at,
        ad.first_demo_occurred_at
    from
        account_users as au
        left join mql_enriched as me
            on au.account_user_id = me.account_user_id
        left join activities_post_mql as ad
            on me.account_user_id = ad.account_user_id
        left join opportunities_post_mql as od
            on me.account_user_id = od.account_user_id
),

pre_mql as (
    select
        -- IDs
        au.account_user_id,
        null as owner_id,
        apm.first_activity_owner_id,

        -- Strings
        null as lifecycle_status,
        null as products_of_interest,
        null as marketing_qualified_reason,
        null as marketing_qualified_reason_details,
        null as qualifying_event_category,
        null as qualifying_event_label,

        -- Booleans
        null as is_unrouted,

        -- Dates
        opm.sales_qualified_date as sales_qualified_date,
        opm.sales_qualified_marketing_direct_date as sales_qualified_marketing_direct_date,
        opm.sales_qualified_marketing_influenced_date as sales_qualified_marketing_influenced_date,
        opm.opportunity_won_date as opportunity_won_date,
        opm.opportunity_cross_sell_sales_qualified_date as opportunity_cross_sell_sales_qualified_date,
        opm.unqualified_date as unqualified_date,

        -- Timestamps
        null as marketing_qualified_at,
        apm.first_sales_activity_at as first_sales_activity_at,
        apm.first_demo_booked_at as first_demo_booked_at,
        apm.first_demo_occurred_at as first_demo_occurred_at
    from
        account_users as au
        left join activities_pre_mql as apm
            on au.account_user_id = apm.account_user_id
        left join opportunities_pre_mql as opm
            on au.account_user_id = opm.account_user_id
),

unioned as (
    select * from post_mql
    union distinct
    select * from pre_mql
),

-- We have to double-aggregate here as a user
final as (
    select
        {{ dbt_utils.generate_surrogate_key(['account_user_id', 'marketing_qualified_at']) }} as unique_key,
        account_user_id,
        owner_id,
        min_by(first_activity_owner_id, first_sales_activity_at) as first_activity_owner_id,
        lifecycle_status,
        products_of_interest,
        marketing_qualified_reason,
        marketing_qualified_reason_details,
        qualifying_event_category,
        qualifying_event_label,
        is_unrouted,
        min(sales_qualified_date) as sales_qualified_date,
        min(sales_qualified_marketing_direct_date) as sales_qualified_marketing_direct_date,
        min(sales_qualified_marketing_influenced_date) as sales_qualified_marketing_influenced_date,
        min(opportunity_won_date) as opportunity_won_date,
        min(opportunity_cross_sell_sales_qualified_date) as opportunity_cross_sell_sales_qualified_date,
        min(unqualified_date) as unqualified_date,
        min(marketing_qualified_at) as marketing_qualified_at,
        min(first_sales_activity_at) as first_sales_activity_at,
        min(first_demo_booked_at) as first_demo_booked_at,
        min(first_demo_occurred_at) as first_demo_occurred_at
    from unioned
    group by all
)

select * from final
