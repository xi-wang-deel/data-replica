-- int_salesforce_opportunity_qualifying_source_category

{{ config(
    schema = 'salesforce',
    materialized = 'table',
    tags = ['salesforce']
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

{% set main_reasons = ('% Demo%', 'PQL', 'WhatsApp Direct Website', 'Free Account Sign Up', 'Product Self Sign Up') %}
-- starting from when we can attribute QSC, tied to MQL start date
{% set history_start_date = '2025-03-10' %}
-- start of the date when we pushing QSC defined by Snowflake to Salesforce
{% set sf_stamp_start_date = '2025-07-01' %}

with opportunities as (
    select
        o.opportunity_id,
        o.opportunity_name,
        o.sales_qualified_date,
        o.opportunity_created_date,
        o.opportunity_created_by_id,
        o.qualifying_source_category as qualifying_source_category_src,
        -- horseman from Opp is not used directly but rather derived from qualifying_source_category
        case
            when o.qualifying_source_category in ('Inbound Marketing Direct', 'Inbound Product', 'Direct Website Demo', 'In-App Demo', 'Self Sign Up')
                then 'Marketing'
            when o.qualifying_source_category in ('Outbound AE', 'AE Outbound')
                then 'AE'
            when
                o.qualifying_source_category in (
                    'Outbound SDR', 'Inbound Marketing Influenced', 'Inbound Marketing Influenced Demo',
                    'Inbound Partner Influenced', 'SDR Outbound', 'Marketing Influenced', 'Partner Influenced', 'CS Influenced'
                )
                then 'SDR'
            when o.qualifying_source_category in ('Inbound Partner', 'Partner Demo', 'Partner Referral')
                then 'Partner'
            when o.qualifying_source_category = 'CS Direct'
                then 'CS'
            else 'no_qualifying_horseman_attributed'
        end as horseman_src,
        o.account_id,
        -- role of the creator at the time of creation
        max_by(uh.role_group, uh.partition_date) as opportunity_created_by_role_group
    from
        {{ ref('stg_salesforce_deel__opportunities') }} as o
        -- created role by the time of opportunity creation
        left join {{ ref('int_salesforce_users_daily') }} as uh
            on
                o.opportunity_created_by_id = uh.user_id
                and o.opportunity_created_date >= uh.partition_date
    group by all
),

opportunity_history as (
    select
        *,
        -- handle timezone issues as snowflake store timestamps in UTC but sales_qualified_date_c is a date and can't be converted
        partition_date - interval '1 day' as partition_date_corrected
    from {{ ref('stg_salesforce_deel__opportunities_daily') }}
    where
        partition_date >= '{{ history_start_date }}'
),

activities as (
    select
        *,
        -- for auto personal schedule use created_date, not activity_date
        iff(meeting_type = 'SDR Outbound Demo', created_date, activity_date) as meaningful_activity_date,
        -- for auto personal schedule, no need to check owner but for other should be SDR by the time of activity
        coalesce(meeting_type = 'SDR Outbound Demo' or activity_owner_role_group = 'SDR', false) as has_correct_meaningful_activity_owner
    from {{ ref('int_salesforce_activities') }}
    where
        (
            -- activity calls
            (
                call_disposition like any ('%Meeting Scheduled%', '%Answered%')
                and call_disposition not in ('Answered - No Longer with Company', 'Answered- Hang Up')
            )
            -- activity linkedin
            or startswith(subject, 'Message sent from Sales Navigator')
            -- activity email
            or (
                startswith(subject, '[Outreach] [Email] [In]')
                and not is_auto_reply
            )
            -- activity gifts
            or startswith(subject, '[Reachdesk] claim')
            -- auto personal schedule
            or meeting_type = 'SDR Outbound Demo'
        )
        and has_correct_meaningful_activity_owner = true
        -- only activities of contacts with accounts
        and contact_id is not null
        and account_id is not null
),

account_users as (
    select * from {{ ref('int_account_users') }}
    where contact_id is not null
),

qsc_conditions_mapping as (
    select * from {{ ref('qualifying_source_category_mapping') }}
),

reattribution_mapping as (
    select * from {{ ref('qualifying_source_category_reattribution_flow') }}
),

cases as (
    select * from {{ ref('int_salesforce_cases') }}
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
    where mq.marketing_qualified_at >= '{{ history_start_date }}'
),

with_opportunity_history as (
    select
        o.opportunity_id,
        o.opportunity_name,
        o.sales_qualified_date,
        o.opportunity_created_date,
        o.opportunity_created_by_id,
        o.qualifying_source_category_src,
        o.horseman_src,
        o.account_id,
        o.opportunity_created_by_role_group,
        -- main POC and CSM should be set at the time of qualification
        max_by(oh.main_poc_c, iff(o.sales_qualified_date >= oh.partition_date_corrected, oh.partition_date_corrected, null)) as opportunity_main_poc_contact_id_at_sqo,
        coalesce(max_by(oh.account_csm_manager_c, iff(o.sales_qualified_date >= oh.partition_date_corrected, oh.partition_date_corrected, null)) is not null, false) as has_account_csm_manager_at_sqo,
        -- SDR owner should be set at the time of qualification, but we add 10 days to catch the case when the SDR owner is set after the opportunity is qualified
        coalesce(max_by(oh.sdr_owner_user_c, oh.partition_date_corrected) is not null, false) as has_opportunity_sdr_owner_id_at_sqo
    from
        opportunities as o
        left join opportunity_history as oh
            on
                o.opportunity_id = oh.id
                -- add 10 days to catch the case when the SDR owner is set after the opportunity is qualified
                and dateadd('days', 10, o.sales_qualified_date) >= oh.partition_date_corrected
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
            not marketing_qualified_reason_at_sqo like any {{ main_reasons }},
            false
        ) as has_other_mql_reason -- helper column
    from
        with_opportunity_history as ob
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
        max(ac.meaningful_activity_date) as last_sdr_meaningful_activity_date,
        coalesce(max(ac.meaningful_activity_date) is not null, false) as has_sdr_meaningful_connection
    from
        with_mql_history as wmh
        -- get activities of all contacts linked to the account of the opportunity
        left join activities as ac
            on
                wmh.account_id = ac.account_id
                and wmh.marketing_qualified_date_at_sqo > ac.meaningful_activity_date
                and dateadd('days', -60, wmh.marketing_qualified_date_at_sqo) <= ac.meaningful_activity_date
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
            on
                c.qsc_reattribution_case = rm.qualifying_source_category_reattribution_case
                and qsc.qualifying_source_category_initial = rm.qualifying_source_category_from
),

with_qsc_final_reattribution as (
    select
        fr.opportunity_id,
        fr.opportunity_name,
        fr.opportunity_created_by_id,
        fr.opportunity_created_date,
        fr.sales_qualified_date,
        fr.qualifying_source_category_src,
        fr.horseman_src,
        fr.opportunity_main_poc_contact_id_at_sqo,
        fr.marketing_qualified_date_at_sqo,
        fr.marketing_qualified_reason_at_sqo,
        fr.opportunity_created_by_role_group,
        fr.has_opportunity_sdr_owner_id_at_sqo,
        fr.has_account_csm_manager_at_sqo,
        fr.has_mql_to_sqo_within_90d,
        fr.has_other_mql_reason,
        fr.has_sdr_meaningful_connection,
        fr.last_sdr_meaningful_activity_date,
        max(fr.reattribution_case_created_at) as last_reattribution_case_created_at,
        max_by(fr.qsc_reattribution_case, fr.reattribution_case_created_at) as last_qsc_reattribution_case,
        coalesce(
            max_by(
                -- first match for *this* case, else keep last to-value, else stick to the original
                coalesce(rm.qualifying_source_category_to, fr.qualifying_source_category_first_reattribution),
                -- final reattirbuted qsc based on case, if any
                iff(fr.reattribution_case_created_at is not null, fr.reattribution_case_created_at, fr.sales_qualified_date)
            ),
            'no_qualifying_source_category_attributed'
        ) as qualifying_source_category_gtm
    from with_qsc_first_reattribution as fr
        left join reattribution_mapping as rm
            on
                fr.qsc_reattribution_case = rm.qualifying_source_category_reattribution_case
                and fr.qualifying_source_category_first_reattribution = rm.qualifying_source_category_from
    group by all
),

with_horseman as (
    select
        *,
        case
            when qualifying_source_category_gtm in ('Direct Website Demo', 'In-App Demo', 'Self Sign Up') then 'Marketing'
            when qualifying_source_category_gtm = 'CS Direct' then 'CS'
            when qualifying_source_category_gtm in ('Partner Demo', 'Partner Referral') then 'Partner'
            when qualifying_source_category_gtm in ('SDR Outbound', 'CS Influenced') then 'SDR'
            when qualifying_source_category_gtm = 'AE Outbound' then 'AE'
            when
                qualifying_source_category_gtm in ('Marketing Influenced', 'Partner Influenced', 'Product Influenced')
                and last_qsc_reattribution_case = 'SDR'
                then 'SDR'
            when
                qualifying_source_category_gtm in ('Marketing Influenced', 'Partner Influenced', 'Product Influenced')
                and has_opportunity_sdr_owner_id_at_sqo = true
                then 'SDR'
            when
                qualifying_source_category_gtm in ('Marketing Influenced', 'Partner Influenced', 'Product Influenced')
                and has_opportunity_sdr_owner_id_at_sqo = false
                then 'AE'
            else 'no_qualifying_horseman_attributed'
        end as horseman_gtm
    from with_qsc_final_reattribution
),

final as (
    select
        *,
        -- new QSC stamped from Snowflake only after decided cut off date
        iff(sales_qualified_date >= '{{ sf_stamp_start_date }}', qualifying_source_category_gtm, qualifying_source_category_src)
            as qualifying_source_category,
        iff(sales_qualified_date >= '{{ sf_stamp_start_date }}', horseman_gtm, horseman_src) as horseman
    from with_horseman
)

select * from final
