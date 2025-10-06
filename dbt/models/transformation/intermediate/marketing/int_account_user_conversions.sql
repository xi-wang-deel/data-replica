-- int_account_user_conversions

{{ config(
   materialized = 'table',
   schema = 'marketing',
   tags = ['salesforce']
 )
}}

with marketing_qualified as (
    select * from {{ ref('int_account_user_marketing_qualification') }}
),

account_users as (
    select * from {{ ref('int_account_user_enriched') }}
),

salesforce_users as (
    select * from {{ ref('int_salesforce_users') }}
),

salesforce_users_daily as (
    select * from {{ ref('int_salesforce_users_daily') }}
),

salesforce_activities as (
    select * from {{ ref('int_salesforce_activities') }}
),

salesforce_opportunities as (
    select * from {{ ref('int_salesforce_opportunities') }}
),

salesforce_contact_history as (
    select
        ch.*,
        au.account_user_id,
        ch.new_value in ('Unqualified', 'Nurture') as is_unqualified_nurtured,
        case when ch.field_changed = 'Owner' then ch.new_value end as owner_id
    from {{ ref('stg_salesforce_deel__contact_history') }} as ch
        left join account_users as au
            on ch.contact_id = au.contact_id
    where (
        ch.field_changed = 'Contact_Status__c'
        and ch.new_value in ('Unqualified', 'Nurture')
    )
    or ch.field_changed = 'Owner'
),

salesforce_lead_history as (
    select
        lh.*,
        au.account_user_id,
        lh.new_value in ('Unqualified', 'Nurture') as is_unqualified_nurtured,
        case when lh.field_changed = 'Owner' then lh.new_value end as owner_id
    from {{ ref('stg_salesforce_deel__lead_history') }} as lh
        left join account_users as au
            on lh.lead_id = au.lead_id
    where (
        lh.field_changed = 'Status'
        and lh.new_value in ('Unqualified', 'Nurture')
    )
    or lh.field_changed = 'Owner'
),


salesforce_contact_lead_history as (
    select * from salesforce_contact_history
    union all
    select * from salesforce_lead_history
),

marketing_campaigns as (
    select * from {{ ref('int_tmp_marketing_campaigns') }}
),

marketing_programs as (
    select * from {{ ref('int_marketing_programs') }}
),

marketing_qualified_enriched as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['mq.utm_campaign', 'mq.utm_source']
        ) }} as marketing_campaign_unique_key,
        mq.*,
        mc.funnel_stage,
        {{ dbt_utils.generate_surrogate_key(
            ['mq.utm_medium', 'coalesce(mc.is_searchbrand_type, false)', 'coalesce(mc.is_abm_campaign, false)']
        ) }} as marketing_program_unique_key,
        mp.marketing_program,
        mp.marketing_team,
        case
            when mq.products_of_interest is null or mq.products_of_interest in ('general', 'eor', 'ic', 'cor') then 'general'
            when mq.products_of_interest in ('eng', 'comp', 'ats', 'wfp') then 'hris'
            else mq.products_of_interest
        end as product_routing_category
    from marketing_qualified as mq
        left join marketing_campaigns as mc
            on marketing_campaign_unique_key = mc.unique_key
        left join marketing_programs as mp
            on marketing_program_unique_key = mp.unique_key
),

-- Enrich each account_user + mql with info of account user owner
account_users_mql_enriched as (
    select
        {{ dbt_utils.generate_surrogate_key(['au.account_user_id', 'mq.marketing_qualified_at']) }} as unique_key,
        au.account_user_id,
        mq.* exclude (account_user_id, unique_key),
        au.contact_id,
        au.owner_id,
        au.account_user_email_domain,
        au.sub_region_enriched,
        sud.name in ('Frank Owner', 'SFDC Admin') or au.owner_id is null
        or sud.name like '%Integration%' as is_unrouted
    from
        account_users as au
        left join marketing_qualified_enriched as mq
            on au.account_user_id = mq.account_user_id
        left join salesforce_users_daily as sud
            on
                au.owner_id = sud.user_id
                and mq.marketing_qualified_at::date = sud.partition_date
),

routing as (
    select
        au.unique_key,

        au.marketing_qualified_reason like ('% Demo') as is_demo_request,
        sud.sales_role in ('Solutions Consultant', 'AE') or su.sales_role in ('Solutions Consultant', 'AE') as is_ae_routed,
        sud.sales_role in ('SDR') or su.sales_role in ('SDR') as is_sdr_routed,
        sud.sales_role in ('GWC', 'GWC SDR') or su.sales_role in ('GWC', 'GWC SDR') as is_gwc_routed,

        coalesce(au.sub_region_enriched = sud.sub_region, false) as has_correct_routing_sub_region,
        coalesce(au.product_routing_category = sud.product_routing_category, false)
        or coalesce(au.product_routing_category = su.product_routing_category, false) as has_correct_routing_product,
        case
            when is_demo_request and is_ae_routed then true
            when au.product_routing_category != 'general' and is_sdr_routed then true
            when not is_demo_request and is_sdr_routed then true
            when au.event_lifecycle_status != 'new_logo' and is_gwc_routed then true
            else false
        end as has_correct_routing_role,
        has_correct_routing_product and has_correct_routing_role as has_correct_routing
    from
        account_users_mql_enriched as au
        left join salesforce_contact_lead_history as clh
            on
                au.account_user_id = clh.account_user_id
                and clh.owner_id is not null
                and clh.changed_at between au.marketing_qualified_at and au.marketing_qualified_at + interval '90 days'
        left join salesforce_users_daily as sud
            on
                clh.owner_id = sud.user_id
                and au.marketing_qualified_at::date - 1 = sud.partition_date
        left join salesforce_users as su
            on
                au.owner_id = su.user_id
),

routing_aggregated as (
    select
        unique_key,
        max(is_sdr_routed) as is_sdr_routed,
        max(has_correct_routing_sub_region) as has_correct_routing_sub_region,
        max(has_correct_routing_product) as has_correct_routing_product,
        max(has_correct_routing_role) as has_correct_routing_role,
        max(has_correct_routing) as has_correct_routing
    from routing
    group by 1
),

-- Gather all activities following an MQL, or all activities for a user if non-MQLd
activities as (
    select
        me.unique_key,
        me.marketing_qualified_at is null
        or (
            amql.created_at between me.marketing_qualified_at and me.marketing_qualified_at + interval '90 days'
        ) as is_in_conversion_window,
        case when is_in_conversion_window then amql.created_at end as created_at,
        case when is_in_conversion_window then amql.meeting_type end as meeting_type,
        case when is_in_conversion_window then amql.is_no_show end as is_no_show,
        case when is_in_conversion_window then amql.activity_at end as activity_at,
        case when is_in_conversion_window then amql.activity_owner_id end as activity_owner_id
    from
        account_users_mql_enriched as me
        left join salesforce_activities as amql
            on
                me.account_user_id = amql.account_user_id
                and amql.activity_owner_role in ('SDR', 'Solutions Consultant', 'AE', 'GWC', 'GWC SDR')
),

-- Aggregate metrics on account_user + mql timestamp. If user has never MQLd their first activities since creation will be used
activities_aggregated as (
    select
        unique_key,
        min(created_at) as first_sales_activity_at,
        min(case when meeting_type = 'Inbound Demo' then created_at end) as first_demo_booked_at,
        min(case
            when meeting_type = 'Inbound Demo' and is_no_show = false and activity_at::date <= current_date
                then activity_at
        end) as first_demo_occurred_at,
        min_by(activity_owner_id, created_at) as first_activity_owner_id,
        count(*) as activities
    from
        activities
    group by 1
),

-- Gather all opportunities following an MQL, or all activities for a user if non-MQLd
opportunities as (
    select
        me.unique_key,
        me.marketing_qualified_at is null
        or (omql.sales_qualified_date between me.marketing_qualified_at::date and me.marketing_qualified_at + interval '90 days')
            as is_in_conversion_window,
        case when is_in_conversion_window then omql.sales_qualified_date end as sales_qualified_date,
        case when is_in_conversion_window then omql.qualifying_source_category end as qualifying_source_category,
        case when is_in_conversion_window then omql.qualifying_horseman end as qualifying_horseman,
        case when is_in_conversion_window then omql.opportunity_won_date end as opportunity_won_date,
        case when is_in_conversion_window then omql.opportunity_type_gtm end as opportunity_type_gtm,
        case when is_in_conversion_window then omql.stage_name end as stage_name,
        case when is_in_conversion_window then omql.opportunity_close_date end as opportunity_close_date
    from
        account_users_mql_enriched as me
        left join salesforce_opportunities as omql
            on me.contact_id = omql.opportunity_main_poc_contact_id
),

-- Aggregate opportunity metrics on account_user + mql timestamp. If user has never MQLd their first opportunity since creation will be used
opportunities_aggregated as (
    select
        unique_key,
        min(sales_qualified_date) as sales_qualified_date,
        min(case
            when qualifying_source_category = 'Marketing Influenced'
                then sales_qualified_date
        end) as sales_qualified_marketing_influenced_date,
        min(case when qualifying_horseman = 'Marketing' then sales_qualified_date end) as sales_qualified_marketing_direct_date,
        min(opportunity_won_date) as opportunity_won_date,
        min(case when opportunity_type_gtm = 'cross-sell' then sales_qualified_date end) as opportunity_cross_sell_sales_qualified_date
    from opportunities
    group by 1
),

unqualified_events as (
    select
        me.unique_key,
        me.marketing_qualified_at is null
        or (
            clh.changed_at between me.marketing_qualified_at and me.marketing_qualified_at + interval '90 days'
        ) as is_in_conversion_window,
        case when is_in_conversion_window and clh.new_value = 'Unqualified' then clh.changed_at end as unqualified_at,
        case when is_in_conversion_window and clh.new_value = 'Nurture' then clh.changed_at end as nurtured_at
    from
        account_users_mql_enriched as me
        left join salesforce_contact_lead_history as clh
            on
                me.account_user_id = clh.account_user_id
                and clh.is_unqualified_nurtured = true
),

unqualified_events_aggregated as (
    select
        unique_key,
        min(unqualified_at) as unqualified_at,
        min(nurtured_at) as nurtured_at
    from unqualified_events
    group by 1
),

final as (
    select
        -- IDs
        me.unique_key,
        me.account_user_id,
        me.owner_id,
        aa.first_activity_owner_id,

        -- Strings
        me.event_lifecycle_status as lifecycle_status,
        me.products_of_interest,
        me.marketing_qualified_reason,
        me.marketing_qualified_reason_group,
        me.event_category as qualifying_event_category,
        me.event_engagement_level as qualifying_event_engagement_level,
        me.event_label as qualifying_event_label,
        me.event_host as qualifying_event_host,
        me.event_label as qualifying_event_asset,
        coalesce(me.funnel_stage, 'no_funnel_stage_attributed') as funnel_stage,
        coalesce(me.marketing_program, 'no_marketing_program_attributed') as marketing_program,
        coalesce(me.marketing_team, 'no_marketing_team_attributed') as marketing_team,
        me.utm_campaign,
        me.utm_source,
        me.utm_content,
        me.utm_term,
        me.account_user_email_domain,

        -- Numerics
        aa.activities,

        -- Booleans
        me.is_unrouted,
        r.is_sdr_routed,
        r.has_correct_routing_sub_region,
        r.has_correct_routing_product,
        r.has_correct_routing_role,
        r.has_correct_routing,

        -- Dates
        oa.sales_qualified_date,
        oa.sales_qualified_marketing_direct_date,
        oa.sales_qualified_marketing_influenced_date,
        oa.opportunity_won_date,
        oa.opportunity_cross_sell_sales_qualified_date,

        -- Timestamps
        me.marketing_qualified_at,
        me.event_list_uploaded_at,
        aa.first_sales_activity_at,
        aa.first_demo_booked_at,
        aa.first_demo_occurred_at,
        uea.unqualified_at,
        uea.nurtured_at,
        case when aa.first_sales_activity_at is null then least_ignore_nulls(uea.unqualified_at, uea.nurtured_at) end as rejected_at
    from
        account_users_mql_enriched as me
        left join activities_aggregated as aa
            on me.unique_key = aa.unique_key
        left join opportunities_aggregated as oa
            on me.unique_key = oa.unique_key
        left join unqualified_events_aggregated as uea
            on me.unique_key = uea.unique_key
        left join routing_aggregated as r
            on me.unique_key = r.unique_key
)

select * from final
