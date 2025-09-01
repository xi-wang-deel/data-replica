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
    'is_opportunity_created_before_mql'
] %}

-- starting from when we can attribute QSC, tied to MQL start date
{% set marketing_qualified_cutoff_date = '2025-03-10' %}
/* cutoff date for SQOs, marking when QSC data defined by Snowflake started syncing to Salesforce.
   used also as filter for history tables to get the data at the time of SQO
*/
{% set sales_qualified_cutoff_date = '2025-07-01' %}
-- The date we freeze the QSC data for historical snapshot
{% set historical_snapshot_date = '2025-08-28' %}


with opportunities_base as (
    select * from {{ ref('stg_salesforce_deel__opportunities') }}
),

user_history as (
    select * from {{ ref('int_salesforce_users_daily') }}
),

opportunity_history as (
    select
        *,
        -- handle timezone issues as snowflake store timestamps in UTC but sales_qualified_date_c is a date and can't be converted
        partition_date - interval '1 day' as partition_date_corrected
    from {{ ref('int_salesforce_opportunities_daily') }}
    where
        partition_date >= '{{ sales_qualified_cutoff_date }}'
),

account_history as (
    select * from {{ ref('int_salesforce_accounts_daily') }}
    where
        partition_date >= '{{ sales_qualified_cutoff_date }}'
),

activities as (
    select
        account_id,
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
    where mq.marketing_qualified_at >= '{{ marketing_qualified_cutoff_date }}'
),

-- Start calculating current Qualifying Source Category
with_user_history as (
    select
        o.opportunity_id,
        o.opportunity_name,
        o.sales_qualified_date,
        o.opportunity_created_at,
        o.opportunity_close_date,
        lower(o.stage_name) as stage_name,
        o.account_id,
        -- role of the creator at the time of creation
        max_by(uh.role_group, uh.partition_date) as opportunity_created_by_role_group
    from opportunities_base as o
        -- created role by the time of opportunity creation
        left join user_history as uh
            on
                o.opportunity_created_by_id = uh.user_id
                and o.opportunity_created_date >= uh.partition_date
    where
        o.sales_qualified_date >= '{{ sales_qualified_cutoff_date }}'
    group by all
),

with_opportunity_history as (
    select
        wuh.opportunity_id,
        wuh.opportunity_name,
        wuh.sales_qualified_date,
        wuh.opportunity_created_at,
        wuh.opportunity_close_date,
        wuh.stage_name,
        wuh.account_id,
        wuh.opportunity_created_by_role_group,
        -- main POC and CSM should be set at the time of qualification
        max_by(
            oh.main_poc_contact_id,
            iff(wuh.sales_qualified_date >= oh.partition_date_corrected, oh.partition_date_corrected, null)
        ) as opportunity_main_poc_contact_id_at_sqo,
        coalesce(
            max_by(
                oh.account_csm_manager_id,
                iff(wuh.sales_qualified_date >= oh.partition_date_corrected, oh.partition_date_corrected, null)
            ) is not null, false
        ) as has_account_csm_manager_at_sqo,
        -- SDR owner should be set at the time of qualification, but we add 10 days to catch the case when the SDR owner is set after the opportunity is qualified
        coalesce(max_by(oh.sdr_owner_id, oh.partition_date_corrected) is not null, false) as has_opportunity_sdr_owner_id_at_sqo
    from
        with_user_history as wuh
        left join opportunity_history as oh
            on
                wuh.opportunity_id = oh.opportunity_id
                -- add 10 days to catch the case when the SDR owner is set after the opportunity is qualified
                and dateadd('days', 10, wuh.sales_qualified_date) >= oh.partition_date_corrected
    group by all
),

with_mql_history as (
    select
        ob.*,
        max(mqlh.marketing_qualified_date) as marketing_qualified_date_at_sqo,
        max_by(mqlh.marketing_qualified_reason, mqlh.marketing_qualified_at) as marketing_qualified_reason_at_sqo,
        coalesce(
            datediff(day, marketing_qualified_date_at_sqo, ob.sales_qualified_date) <= 90,
            false
        ) as has_mql_to_sqo_within_90d,
        coalesce(ob.opportunity_created_at <= max(mqlh.marketing_qualified_at), false) as is_opportunity_created_before_mql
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
        -- check if there are any activities of any contacts linked to the account of the opportunity
        exists(
            select 1
            from activities as ac
            where
                ac.account_id = wmh.account_id
                and ac.meaningful_activity_date < wmh.marketing_qualified_date_at_sqo
                and ac.meaningful_activity_date >= dateadd('day', -60, wmh.marketing_qualified_date_at_sqo)
        ) as has_sdr_meaningful_connection
    from
        with_mql_history as wmh
),

with_qsc_defined as (
    select
        smc.*,
        min_by(c.qualifying_source_category_gtm, c.priority) as qualifying_source_category_initial,
        min_by(c.horseman_gtm, c.priority) as horseman_initial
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
        fr.opportunity_created_at,
        fr.sales_qualified_date,
        fr.opportunity_close_date,
        fr.stage_name,
        fr.account_id,
        fr.opportunity_main_poc_contact_id_at_sqo,
        fr.marketing_qualified_date_at_sqo,
        fr.marketing_qualified_reason_at_sqo,
        fr.opportunity_created_by_role_group,
        fr.has_opportunity_sdr_owner_id_at_sqo,
        fr.has_account_csm_manager_at_sqo,
        fr.has_mql_to_sqo_within_90d,
        fr.is_opportunity_created_before_mql,
        fr.has_sdr_meaningful_connection,
        fr.horseman_initial,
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
        ) as qualifying_source_category
    from with_qsc_first_reattribution as fr
        left join reattribution_mapping as rm
            on
                fr.qsc_reattribution_case = rm.qualifying_source_category_reattribution_case
                and fr.qualifying_source_category_first_reattribution = rm.qualifying_source_category_from
    group by all
),

qualifying_source_category_current as (
    select
        *,
        coalesce(
            case
                when
                    last_qsc_reattribution_case = 'SDR'
                    and qualifying_source_category != 'no_qualifying_source_category_attributed'
                    then 'SDR'
                when
                    last_qsc_reattribution_case = 'Partner'
                    and qualifying_source_category in ('Partner Demo', 'Partner Referral')
                    then 'Partner'
                when
                    last_qsc_reattribution_case = 'Partner'
                    and qualifying_source_category = 'Partner Influenced'
                    and has_opportunity_sdr_owner_id_at_sqo = true
                    then 'SDR'
                when
                    last_qsc_reattribution_case = 'Partner'
                    and qualifying_source_category = 'Partner Influenced'
                    and has_opportunity_sdr_owner_id_at_sqo = false
                    then 'AE'
                else horseman_initial
            end, 'no_qualifying_horseman_attributed'
        ) as horseman
    from with_qsc_final_reattribution
),

-- noqa: disable=ST03,PRS,RF02
/* On the top of QSC, add new field the SC Referral Source:
    If the account has had an open or closed won opportunity in the last 90 days before this one,
    and the account owner is an AE or GWC, then the QSC is overwritten as AE or GWC Referral.
    Otherwise, fallback to the original QSC.
*/
qualifying_source_category_current_enriched as (
    select
        qscc.*,
        exists(
            select 1
            from opportunities_base as ob
            where
                ob.account_id = qscc.account_id
                -- the account should have either an open opportunity before this one or a closed won opportunity in the last 90 days before this one
                and ob.opportunity_created_at < qscc.opportunity_created_at
                and (
                    ob.opportunity_close_date > qscc.opportunity_created_at::date
                    or (
                        ob.stage_name = 'closed won'
                        and ob.opportunity_close_date between dateadd('days', -90, qscc.opportunity_created_at::date)
                        and qscc.opportunity_created_at::date
                    )
                )
        ) as has_account_had_open_or_closed_won_opportunity,
        case
            when
                has_account_had_open_or_closed_won_opportunity
                and uh.solution_consultant_role in ('AE', 'GWC')
                then uh.solution_consultant_role || ' Referral'
            else coalesce(nullif(qscc.qualifying_source_category, 'no_qualifying_source_category_attributed'), 'no_solution_consultant_referral_source_attributed')
        end as solution_consultant_referral_source_category
    from qualifying_source_category_current as qscc
        left join account_history as ah
            on
                qscc.account_id = ah.account_id
                and qscc.sales_qualified_date = ah.partition_date
        -- account owner properties at the time of qualification
        left join user_history as uh
            on
                ah.account_owner_id = uh.user_id
                and ah.partition_date = uh.partition_date
),

/*Historical Qualifying Source Category& Horseman stamped by Salesforce before Snowflake took over.
  Freezed to protect the data from being overwritten or changed.
*/
qualifying_source_category_historical as (
    select
        uh.opportunity_id,
        uh.sales_qualified_date,
        uh.qualifying_source_category,
        uh.horseman
    from opportunity_history as uh
    where
        uh.partition_date = '{{ historical_snapshot_date }}'
        and (
            uh.sales_qualified_date < '{{ sales_qualified_cutoff_date }}'
            -- there are old records without the sales qualified date but with qualifying source category
            or (uh.sales_qualified_date is null and nullif(uh.qualifying_source_category, 'no_qualifying_source_category_attributed') is not null)
        )
        -- exclude opportunities that included in the current
        and not exists (select 1 from qualifying_source_category_current_enriched as qscc where qscc.opportunity_id = uh.opportunity_id)
),

qualifying_source_category_base as (
    select * from qualifying_source_category_current_enriched

    union by name

    select * from qualifying_source_category_historical
),
-- noqa: enable=ST03,PRS,RF02


final as (
    select
        -- IDs
        opportunity_id,
        account_id,
        opportunity_main_poc_contact_id_at_sqo,

        -- Strings
        opportunity_name,
        marketing_qualified_reason_at_sqo,
        opportunity_created_by_role_group,
        last_qsc_reattribution_case,
        qualifying_source_category,
        horseman,
        solution_consultant_referral_source_category,

        -- Booleans
        has_opportunity_sdr_owner_id_at_sqo,
        has_account_csm_manager_at_sqo,
        has_mql_to_sqo_within_90d,
        has_sdr_meaningful_connection,
        is_opportunity_created_before_mql,
        has_account_had_open_or_closed_won_opportunity,

        -- Dates/Timestamps
        opportunity_created_at,
        sales_qualified_date,
        marketing_qualified_date_at_sqo,
        last_reattribution_case_created_at

    from qualifying_source_category_base
)

select * from final
