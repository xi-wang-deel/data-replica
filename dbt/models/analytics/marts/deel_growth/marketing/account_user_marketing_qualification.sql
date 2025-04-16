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
        sus.user_id is not null or au.sdr_owner_id is null as is_unrouted_sdr,
        sua.user_id is not null or au.ae_owner_id is null as is_unrouted_ae

    from
        account_users_marketing_qualified as mq
        left join account_users as au
            on mq.account_user_id = au.account_user_id
        left join salesforce_users as sus
            on
                au.sdr_owner_id = sus.user_id
                and sus.name in ('Frank Owner', 'SFDC Admin')
        left join salesforce_users as sua
            on
                au.ae_owner_id = sua.user_id
                and sua.name in ('Frank Owner', 'SFDC Admin')
),

activities_deduped as (
    select
        me.account_user_id,
        min(case
            when al.activity_owner_role in ('SDR', 'GWC SDR', 'AE') then al.created_at
            when ac.activity_owner_role in ('SDR', 'GWC SDR', 'AE') then ac.created_at
        end) as first_sdr_activity_at,
        min(case
            when al.meeting_type = 'Inbound Demo' then al.created_at
            when ac.meeting_type = 'Inbound Demo' then ac.created_at
        end) as first_demo_booked_at,
        min(case
            when
                al.meeting_type = 'Inbound Demo' and al.is_no_show = false
                and al.activity_date <= current_date then al.activity_at
            when
                ac.meeting_type = 'Inbound Demo' and ac.is_no_show = false
                and ac.activity_date <= current_date then ac.activity_at
        end) as first_demo_occurred_at,
        min_by(
            coalesce(al.activity_owner_id, ac.activity_owner_id),
            coalesce(al.created_at, ac.created_at)
        ) as first_activity_owner_id
    from mql_enriched as me
        left join activities as al
            on
                me.lead_id = al.who_id
                and datediff(days, me.property_assigned_at, al.created_at) between 0 and 90
        left join activities as ac
            on
                me.contact_id = ac.who_id
                and datediff(days, me.property_assigned_at, ac.created_at) between 0 and 90
    group by 1
),

opportunities_deduped as (
    select
        me.account_user_id,
        min(o.sales_qualified_date) as sales_qualified_date,
        min(case
            when o.qualifying_source_category = 'Marketing Influenced'
                then o.sales_qualified_date
        end) as sales_qualified_marketing_influenced_date,
        min(case when o.qualifying_horseman = 'Marketing' then o.sales_qualified_date end) as sales_qualified_marketing_direct_date,
        min(o.opportunity_won_date) as opportunity_won_date,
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

final as (
    select
        -- IDs
        me.unique_key,
        me.account_user_id,
        ad.first_activity_owner_id,

        -- Strings
        me.event_lifecycle_status as lifecycle_status,
        me.products_of_interest,
        me.property_value as marketing_qualified_reason,
        me.property_event_payload as marketing_qualified_reason_details,
        me.event_category as qualifying_event_category,

        -- Booleans
        me.is_unrouted_sdr,
        me.is_unrouted_ae,

        -- Dates
        od.sales_qualified_date,
        od.sales_qualified_marketing_direct_date,
        od.sales_qualified_marketing_influenced_date,
        od.opportunity_won_date,
        od.unqualified_date,

        -- Timestamps
        me.property_assigned_at as marketing_qualified_at,
        ad.first_sdr_activity_at,
        ad.first_demo_booked_at,
        ad.first_demo_occurred_at
    from
        mql_enriched as me
        left join activities_deduped as ad
            on me.account_user_id = ad.account_user_id
        left join opportunities_deduped as od
            on me.account_user_id = od.account_user_id
)

select * from final
