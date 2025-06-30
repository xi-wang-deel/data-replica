-- int_salesforce_opportunity_qualifying_source_category

{{ config(
    schema = 'salesforce',
    materialized = 'table',
    tags = ['bi_daily']
) }}

{% set join_keys = [
    'marketing_qualified_reason_at_sqo',
    'has_mql_to_sqo_within_90d',
    'has_opportunity_sdr_owner_id_at_sqo',
    'opportunity_created_by_role_group',
    'has_sdr_meaningful_connection',
    'has_account_csm_manager_at_sqo',
    'has_other_mql_reason',
] %}

 {% set main_reasons = ('% Demo%', 'PQL', 'WhatsApp Direct Website', 'Free Account Sign Up', 'Activated Product Sign Up') %}
 {% set start_date = '2025-03-10' %}

with opportunities as (
    select
        *,
        opportunity_created_at::date as opportunity_created_date
    from {{ ref('stg_salesforce_deel__opportunities') }}
    where
        sales_qualified_date >= '{{ start_date }}'
),

opportunity_history as (
    select
        *,
        -- handle timezone issues as snowflake store timestamps in UTC but sales_qualified_date_c is a date and can't be converted
        iff(datediff('day', sales_qualified_date_c, created_date) = 1, partition_date - interval '1 day', partition_date) as partition_date_corrected
    from {{ ref('stg_salesforce_deel__opportunities_daily') }}
    where
        sales_qualified_date_c >= '{{ start_date }}'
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
            or startswith(subject, '[Reachdesk] claim')
        )
        and activity_owner_role_group = 'SDR' -- by the time of activity should have sales role
        -- only activities of contacts with accounts
        and contact_id is not null
        and account_id is not null
),

users_history as (
    select * from {{ ref('int_salesforce_users_daily') }}
),

account_users as (
    select * from {{ ref('int_account_users') }}
),

qsc_conditions_mapping as (
    select * from {{ ref('qualifying_source_category_mapping') }}
),

reattribution_mapping as (
    select * from {{ ref('qualifying_source_category_reattribution_flow') }}
),

cases as (
    select * from {{ ref('base_salesforce_deel__cases') }}
    where qsc_reattribution_case is not null
),

-- Marketing Qualified Date & Reason of the contact gets overwritten, we need history to get the at the time of qualification
mql_history as (
    select
        au.contact_id,
        mq.marketing_qualified_at,
        mq.marketing_qualified_at::date as marketing_qualified_date,
        mq.marketing_qualified_reason
    from {{ ref('int_account_user_marketing_qualification') }} as mq
        inner join account_users as au
            on mq.account_user_id = au.account_user_id
    where mq.marketing_qualified_at >= '{{ start_date }}'
        and au.contact_id is not null
),

opportunity_base as (
    select
        o.opportunity_id,
        o.opportunity_name,
        o.sales_qualified_date,
        o.opportunity_created_date,
        o.opportunity_created_by_id,
        o.account_id,
        max_by(uh.role_group, uh.partition_date) as opportunity_created_by_role_group,
        max_by(oh.main_poc_c, oh.partition_date_corrected) as opportunity_main_poc_contact_id_at_sqo,
        coalesce(max_by(oh.sdr_owner_user_c, oh.partition_date_corrected) is not null, false) as has_opportunity_sdr_owner_id_at_sqo,
        coalesce(max_by(oh.account_csm_manager_c, oh.partition_date_corrected) is not null, false) as has_account_csm_manager_at_sqo
    from
        opportunities as o
        left join opportunity_history as oh
            on
                o.opportunity_id = oh.id
                and o.sales_qualified_date >= oh.partition_date_corrected

        -- created role by the time of opportunity creation
        left join users_history as uh
            on
                o.opportunity_created_by_id = uh.user_id
                and o.opportunity_created_date >= uh.partition_date
    group by all
),

with_mql_history as (
    select
        ob.*,
        max(mqlh.marketing_qualified_date) as marketing_qualified_date_at_sqo,
        max_by(mqlh.marketing_qualified_reason, mqlh.marketing_qualified_at) as marketing_qualified_reason_at_sqo,
        coalesce(
            datediff(day, marketing_qualified_date_at_sqo, ob.sales_qualified_date) between 0 and 90,
            false
        ) as has_mql_to_sqo_within_90d,
        coalesce(
            not marketing_qualified_reason_at_sqo like any {{ main_reasons }}
            , false
        ) as has_other_mql_reason -- helper column
    from
        opportunity_base as ob
        -- the last Marketing Qualified date& reason of POC at the time ofqualification
        left join mql_history as mqlh
            on
                ob.opportunity_main_poc_contact_id_at_sqo = mqlh.contact_id
                and ob.sales_qualified_date >= mqlh.marketing_qualified_date
    group by all
),

with_sdr_meaningful_connection as (
    select
        wmh.*,
        coalesce(max(ac.activity_date) is not null, false) as has_sdr_meaningful_connection
    from
        with_mql_history as wmh
        -- get activities of all contacts linked to the account of the opportunity
        left join activities as ac
            on
                wmh.account_id = ac.account_id
                and ac.activity_date between dateadd('days', -60, wmh.marketing_qualified_date_at_sqo) and wmh.marketing_qualified_date_at_sqo
    group by all
),

with_qsc_defined as (
    select
        smc.*,
        min_by(c.qualifying_source_category_gtm, c.priority) as qualifying_source_category_initial
    from with_sdr_meaningful_connection as smc
        left join qsc_conditions_mapping as c
            -- for each rule, null means “don't care”
            on
    {% for key in join_keys %}
                {% if not loop.first -%} and {% endif -%}
                (smc.{{ key }} = c.{{ key }} or c.{{ key }} is null)
    {% endfor %}
    group by all
),

-- Once whole manual case system is moved to activities, these should be removed
with_qsc_first_reattribution as (
    select
        qsc.*,
        c.qsc_reattribution_case,
        c.created_at as reattribution_case_created_at,
        coalesce(
            lag(rm.qualifying_source_category_to) over (partition by c.opportunity_id order by c.created_at),
            qsc.qualifying_source_category_initial
        ) as qualifying_source_category_first_reattribution
    from with_qsc_defined as qsc
        left join cases as c
            on qsc.opportunity_id = c.opportunity_id
        left join reattribution_mapping as rm
            on c.qsc_reattribution_case = rm.qualifying_source_category_reattribution_case 
            and qsc.qualifying_source_category_initial = rm.qualifying_source_category_from
),

with_qsc_final_reattribution as (
    select
        fr.opportunity_id,
        fr.opportunity_name,
        fr.opportunity_created_by_id,
        fr.opportunity_created_date,
        fr.sales_qualified_date,
        fr.opportunity_main_poc_contact_id_at_sqo,
        fr.marketing_qualified_date_at_sqo,
        fr.marketing_qualified_reason_at_sqo,
        fr.opportunity_created_by_role_group,        
        fr.has_opportunity_sdr_owner_id_at_sqo,
        fr.has_account_csm_manager_at_sqo,
        fr.has_mql_to_sqo_within_90d,
        fr.has_other_mql_reason,
        fr.has_sdr_meaningful_connection,    
        max(fr.reattribution_case_created_at) as last_reattribution_case_created_at,
        max_by(fr.qsc_reattribution_case, fr.reattribution_case_created_at) as last_qsc_reattribution_case,
        max_by(
            -- first match for *this* case, else keep last to-value, else stick to the original
            coalesce(rm.qualifying_source_category_to, fr.qualifying_source_category_first_reattribution),
            -- final reattirbuted qsc based on case, if any
            iff(reattribution_case_created_at is not null, reattribution_case_created_at, sales_qualified_date)
        ) as qualifying_source_category_gtm
    from with_qsc_first_reattribution as fr
        left join reattribution_mapping as rm
            on fr.qsc_reattribution_case = rm.qualifying_source_category_reattribution_case 
            and fr.qualifying_source_category_first_reattribution = rm.qualifying_source_category_from
    group by all
),

final as (
    select
        *,
        case
            when qualifying_source_category_gtm in ('Direct Website Demo', 'In-App Demo', 'Self Sign Up') then 'Marketing'
            when qualifying_source_category_gtm = 'CS Direct' then 'CS'
            when qualifying_source_category_gtm in ('Partner Demo', 'Partner Referral') then 'Partner'
            when qualifying_source_category_gtm in ('SDR Outbound', 'CS Influenced') then 'SDR'
            when qualifying_source_category_gtm = 'AE Outbound' then 'AE'
            when qualifying_source_category_gtm in ('Marketing Influenced', 'Partner Influenced', 'Product Influenced') and has_opportunity_sdr_owner_id_at_sqo = true then 'SDR'
            when qualifying_source_category_gtm in ('Marketing Influenced', 'Partner Influenced', 'Product Influenced') and has_opportunity_sdr_owner_id_at_sqo = false then 'AE'
        end as horseman_gtm
    from with_qsc_final_reattribution
)

select * from final
