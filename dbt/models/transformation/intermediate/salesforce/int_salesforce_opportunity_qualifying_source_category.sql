-- int_salesforce_opportunity_qualifying_source_category

{{ config(
    schema = 'salesforce',
    materialized = 'table',
    tags = ['bi_daily']
) }}

{% set join_keys = [
    'marketing_qualified_reason_at_sqo',
    'has_marketing_qualified_to_sqo_within_90d',
    'has_opportunity_sdr_owner_id_at_sqo',
    'opportunity_created_by_role_group',
    'has_mql_reason_null_or_pql_or_over_90d',
    'has_sdr_meaningful_connection',
    'has_meeting_booked_at_sqo',
    'has_account_csm_manager_at_sqo'
] %}

with opportunities as (
    select
        *,
        opportunity_created_at::date as opportunity_created_date
    from {{ ref('stg_salesforce_deel__opportunities') }}
    where
        opportunity_created_at >= '2025-01-01'
        and sales_qualified_date is not null
),

opportunity_history as (
    select
        *,
        -- handle timezone issues as snowflake store timestamps in UTC but sales_qualified_date_c is a date and can't be converted
        iff(datediff('day', sales_qualified_date_c, created_date) = 1, partition_date - interval '1 day', partition_date) as partition_date_corrected
    from {{ ref('stg_salesforce_deel__opportunities_daily') }}
    where created_date >= '2025-01-01'
),

-- All contacts linked to an opportunity
opportunity_contacts as (
    select * from {{ ref('int_salesforce_opportunity_contacts') }}
),

users_history as (
    select * from {{ ref('int_salesforce_users_daily') }}
),

activities as (
    select * from {{ ref('int_salesforce_activities') }}
    where
        (
            (
                call_disposition like any ('%Meeting Scheduled%', '%Answered%')
                and call_disposition not in ('Answered - No Longer with Company', 'Answered- Hang Up')
            )
            or startswith(subject, 'Message sent from Sales Navigator')
            or startswith(subject, '[Outreach] [Email] [In]')
        )
        and activity_owner_role_group = 'SDR' -- by the time of activity should have sales role
),

account_users as (
    select * from {{ ref('int_account_users') }}
),

marketing_qualified as (
    select * from {{ ref('int_account_user_marketing_qualification') }}
),

qsc_conditions_mapping as (
    select * from {{ ref('qualifying_source_category_mapping') }}
),

-- Marketing Qualified Date & Reason of the contact gets overwritten, we need history to get the at the time of qualification
mql_history as (
    select
        au.contact_id,
        mq.marketing_qualified_at as marketing_qualified_at,
        mq.marketing_qualified_at::date as marketing_qualified_date,
        mq.marketing_qualified_reason as marketing_qualified_reason
    from marketing_qualified as mq
        inner join account_users as au
            on mq.account_user_id = au.account_user_id
    where au.contact_id is not null
),

opportunity_base as (
    select
        o.opportunity_id,
        o.sales_qualified_date,
        o.opportunity_created_date,
        o.opportunity_created_by_id,
        coalesce(o.booking_status_at_sqo = 'Booked', false) as has_meeting_booked_at_sqo,
        max_by(oh.main_poc_c, oh.partition_date_corrected) as opportunity_main_poc_contact_id_at_sqo,
        coalesce(max_by(oh.sdr_owner_user_c, oh.partition_date_corrected) is not null, false) as has_opportunity_sdr_owner_id_at_sqo,
        coalesce(max_by(oh.account_csm_manager_c, oh.partition_date_corrected) is not null, false) as has_account_csm_manager_at_sqo
    from
        opportunities as o
        left join opportunity_history as oh
            on
                o.opportunity_id = oh.id
                and o.sales_qualified_date >= oh.partition_date_corrected
    group by all
),

opportunity_base_enriched as (
    select
        ob.*,
        max_by(uh.role_group, uh.partition_date) as opportunity_created_by_role_group,
        coalesce(max(ac.activity_date) is not null, false) as has_sdr_meaningful_connection,
        max(mqlh.marketing_qualified_date) as marketing_qualified_date_at_sqo,
        max_by(mqlh.marketing_qualified_reason, mqlh.marketing_qualified_at) as marketing_qualified_reason_at_sqo,
        coalesce(
            datediff(day, marketing_qualified_date_at_sqo, ob.sales_qualified_date) between 0 and 90,
            false
        ) as has_marketing_qualified_to_sqo_within_90d,
        coalesce(
            (
                marketing_qualified_reason_at_sqo is null
                or marketing_qualified_reason_at_sqo = 'PQL'
                or has_marketing_qualified_to_sqo_within_90d = false
            ),
            false
        ) as has_mql_reason_null_or_pql_or_over_90d
    from
        opportunity_base as ob
        -- created role by the time of opportunity creation
        left join users_history as uh
            on
                ob.opportunity_created_by_id = uh.user_id
                and ob.opportunity_created_date >= uh.partition_date
        -- the last Marketing Qualified date& reason of POC at the time ofqualification
        left join mql_history as mqlh
            on
                ob.opportunity_main_poc_contact_id_at_sqo = mqlh.contact_id
                and ob.sales_qualified_date >= mqlh.marketing_qualified_date
        -- all contacts linked to the opportunity
        left join opportunity_contacts as oc
            on ob.opportunity_id = oc.opportunity_id
            -- activities of all contacts linked to the opportunity
        left join activities as ac
            on
                oc.contact_id = ac.who_id
                and ac.activity_date between dateadd('days', -60, ob.opportunity_created_date) and ob.opportunity_created_date
    group by all
),


final as (
    select
        obe.*,
        min_by(c.qualifying_source_category_gtm, c.priority) as qualifying_source_category_gtm
    from opportunity_base_enriched as obe
        left join qsc_conditions_mapping as c
            -- for each rule, null means “don't care”
            on
    {% for key in join_keys %}
                {% if not loop.first -%} and {% endif -%}
                (obe.{{ key }} = c.{{ key }} or c.{{ key }} is null)
    {% endfor %}
    group by all
)

select * from final
