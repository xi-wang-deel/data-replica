-- rpt_ic_eor_offboardings.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['hourly'],
    persist_docs={"relation": true, "columns": true}
) }}


-- Description:
-- This report is ingested into looker as an explore
-- This report is used to provide ic/eor data for offboardings along with org level, revenue, jira and vitally stats
-- Each row represents a single completion month and contract for ic/eor + revenue data along with their org level jira and vitally stats
-- Example output of table shown here: https://docs.google.com/spreadsheets/d/1obgXY7xejbkVUFF6pWmC8ZBXNmqbh66RjAU4CmeWhQY/edit?pli=1#gid=1864960187

--- Org level data
with organization_csm as ( -- grab all org data and join to user in order to grab the csm related stats
    select
        dim_org.organization_id,
        dim_org.name as organization_name,
        dim_org.account_csm_segment,
        sales_u.user_name as csm,
        sales_m.user_name as csm_manager,
        sales_o.user_name as account_owner
    from {{ ref('dim_organization') }} as dim_org
        left join {{ ref('active_salesforce_users') }} as sales_u
            on dim_org.csm_id = sales_u.user_id
        left join {{ ref('active_salesforce_users') }} as sales_m
            on sales_u.manager_id = sales_m.user_id
        left join {{ ref('active_salesforce_users') }} as sales_o
            on dim_org.owner_id = sales_o.user_id
),

-- revenue data
latest_contract_revenue as ( -- grab saas revenue for latest completed month per contract
    select
        fact_r.contract_id,
        sum(fact_r.revenue_in_usd) as latest_saas_revenue
    from {{ ref('fact_revenues') }} as fact_r
        left join {{ ref('dim_revenue_stream') }} as dim_rev
            on dim_rev.revenue_stream_id = fact_r.revenue_stream_id
    where
        true
        and dim_rev.is_saas = true
        and date_trunc('month', fact_r.revenue_date) = date_trunc('month', current_date()) - interval '1 Months'
    group by 1
),

rolling_6_month_contract_revenue as ( -- grab saas revenue from last 6 months (anchored on current month), calc avg saas revenue by sum/month present
    select
        fact_r.contract_id,
        count(distinct date_trunc(month, fact_r.revenue_date)) as count_months,
        sum(fact_r.revenue_in_usd) as saas_revenue,
        saas_revenue / nullif(count_months, 0) as avg_6month_saas_revenue
    from {{ ref('fact_revenues') }} as fact_r
        left join {{ ref('dim_revenue_stream') }} as dim_rev
            on dim_rev.revenue_stream_id = fact_r.revenue_stream_id
    where
        true
        and dim_rev.is_saas = true
        and fact_r.revenue_date >= date_trunc('month', current_date()) - interval '6 Months'
        and fact_r.revenue_date < date_trunc('month', current_date())
    group by 1
),

-- eor and ic contracts data

eor_offboardings as ( -- grab all EOR contracts with an expected end_date for any given month. Join for information around terminations on those EOR contracts
    select
        date_trunc('month', fact_c.completion_date) as completion_month_date,
        fact_c.organization_id,
        eor_term.termination_id,
        eor_term.termination_id is not null as is_terminated,
        fact_c.contract_id,
        fact_c.contract_oid,
        fact_eor.eor_contract_id,
        fact_c.contract_type,
        eor_term.is_addressable,
        dim_eor.is_internal,
        dim_eor.eor_type,
        fact_c.is_shielded,
        eor_term.end_date,
        eor_term.desired_end_date,
        coalesce(eor_term.end_date, fact_eor.end_date) as eor_anticipated_or_realized_end_date,
        fact_c.completion_date,
        eor_term.request_step__reason as request_step_reason,
        fact_eor.employment_country,
        fact_eor.management_fee_usd,
        fact_eor.eor_management_commission
    from {{ ref('fact_eor_contracts') }} as fact_eor
        left join {{ ref('int_contracts') }} as fact_c
            on fact_eor.contract_id = fact_c.contract_id
        left join {{ ref('eor_termination_flows') }} as eor_term
            on
                eor_term.eor_contract_id = fact_eor.eor_contract_id
                and eor_term.status != 'CANCELLED'
        left join {{ ref('dim_eors') }} as dim_eor
            on fact_eor.eor_id = dim_eor.eor_id
    where
        true
        and fact_eor.is_fully_countersigned = true
        and date_trunc('month', fact_c.completion_date) is not null
),


ic_offboardings as ( -- grab all ic contracts with a completion date in any given month and group by month
    select
        date_trunc('month', fact_c.completion_date) as completion_month_date,
        fact_c.organization_id,
        c_term.contract_termination_id as termination_id,
        c_term.contract_termination_id is not null as is_terminated,
        fact_c.contract_id,
        fact_c.contract_oid,
        null as eor_contract_id,
        fact_c.contract_type,
        c_term.is_addressable,
        null as is_internal,
        null as eor_type,
        fact_c.is_shielded,
        null as end_date,
        null as desired_end_date,
        null as eor_anticipated_or_realized_end_date,
        fact_c.completion_date,
        c_term.termination_reason,
        fact_c.country,
        null as management_fee_usd,
        null as eor_management_commission
    from {{ ref('int_contracts') }} as fact_c
        left join {{ ref('contract_terminations') }} as c_term
            on c_term.contract_id = fact_c.contract_id
    where
        fact_c.contract_type_main = 'ic' and date_trunc('month', fact_c.completion_date) is not null
),

unioned_offboardings as ( -- union ic and ic offboarding contract level data
    select *
    from eor_offboardings
    union all
    select *
    from ic_offboardings
),

ic_eor_offboarding_org_revenue as ( -- join all offboarding contracts to corresponding revenue data. Each row will show latest completed month saas revenue and average 6 month revenue for latest completed month for that contract
    select
        unions.completion_month_date,
        unions.organization_id,
        unions.contract_id,
        unions.eor_contract_id,
        unions.contract_oid,
        unions.contract_type,
        unions.eor_type,
        unions.termination_id,
        unions.is_terminated,
        unions.is_addressable,
        unions.is_internal,
        unions.is_shielded,
        unions.end_date,
        unions.desired_end_date,
        unions.eor_anticipated_or_realized_end_date,
        unions.completion_date,
        unions.request_step_reason,
        unions.employment_country,
        unions.management_fee_usd,
        unions.eor_management_commission,
        -- if contract is eor then saas_revenue and average saas_revenue = management_fee_usd
        case when unions.contract_type = 'eor' then unions.management_fee_usd else latest.latest_saas_revenue end as saas_revenue,
        case when unions.contract_type = 'eor' then unions.management_fee_usd else rolling.avg_6month_saas_revenue end as avg_6month_saas_revenue
    from unioned_offboardings as unions
        left join latest_contract_revenue as latest
            on unions.contract_id = latest.contract_id
        left join rolling_6_month_contract_revenue as rolling
            on unions.contract_id = rolling.contract_id
),

jira_base as ( -- this is the base jira data for CS fields of interest. This retrieves every Jira ticket for client escalation and Success Ops Feedback per org. 1 row per org
    select
        opsf_org_id as organization_id,
        status_name,
        issue_id,
        to_char(date_trunc('month', created_at), 'YYYY-MM-DD') as date_month,
        issue_type,
        issue_summary,
        issue_description,
        rr_team,
        project_key
    from {{ ref('fact_jira_issues') }}
    where
        project_key in ('POST', 'PF')
        and issue_type in (
            'Client Escalation', 'Scale Client Escalations',
            'Success Ops Feedback', 'CS Product feedback', 'General Product feedback', 'Sales Product feedback'
        )
),

jira_previous_3_months as ( -- for each org get previous 3 months worth of jira tickets data based on 1st day of current month
    select
        organization_id,
        count(iff(issue_type in ('Client Escalation', 'Scale Client Escalations'), issue_id, null)) as count_3_month_jira_esc,
        count(iff(issue_type in ('Success Ops Feedback'), issue_id, null)) as count_3_month_jira_feedback
    from jira_base
    where date_month between date_trunc('month', current_date()) - interval '3 Months' and date_trunc('month', current_date())
    group by 1
),

jira_previous_4_months as ( -- for each org get previous 4 months worth of jira tickets data based on 1st day of current month
    select
        organization_id,
        count(iff(issue_type in ('Client Escalation', 'Scale Client Escalations'), issue_id, null)) as count_4_month_jira_esc,
        count(iff(issue_type in ('Success Ops Feedback'), issue_id, null)) as count_4_month_jira_feedback
    from jira_base
    where date_month between date_trunc('month', current_date()) - interval '4 Months' and date_trunc('month', current_date())
    group by 1
),

jira_previous_5_months as ( -- for each org get previous 5 months worth of jira tickets data based on 1st day of current month
    select
        organization_id,
        count(iff(issue_type in ('Client Escalation', 'Scale Client Escalations'), issue_id, null)) as count_5_month_jira_esc,
        count(iff(issue_type in ('Success Ops Feedback'), issue_id, null)) as count_5_month_jira_feedback
    from jira_base
    where date_month between date_trunc('month', current_date()) - interval '5 Months' and date_trunc('month', current_date())
    group by 1
),

jira_previous_6_months as ( -- for each org get previous 6 months worth of jira tickets data based on 1st day of current month
    select
        organization_id,
        count(iff(issue_type in ('Client Escalation', 'Scale Client Escalations'), issue_id, null)) as count_6_month_jira_esc,
        count(iff(issue_type in ('Success Ops Feedback'), issue_id, null)) as count_6_month_jira_feedback
    from jira_base
    where date_month between date_trunc('month', current_date()) - interval '6 Months' and date_trunc('month', current_date())
    group by 1
),

vitally_notes_entity_escalation as ( -- grab Moving to own entity & Client Escalation vitally notes data per org for each 90 days,120 days,150 days, 180 days interval.
    select
        accounts.organization_id,
        notes.created_at as note_created_at,
        notes.category_id as note_category_id,
        case
            when notes.category_id = '0a867b59-ed1f-439a-8d1b-86f262b380a4' then 'Moving to own entity'
            else 'Client Escalation'
        end as note_category_name,
        notes.subject as note_subject,
        case
            when notes.category_id = '0a867b59-ed1f-439a-8d1b-86f262b380a4' then notes.traits['vitally.custom.csmContext']::varchar
            else notes.traits['vitally.custom.problemDescription']::varchar
        end as note_description
    from {{ ref('vitally_api_notes') }} as notes
        left join {{ ref('vitally_accounts_api') }} as accounts
            on notes.accountid = accounts.account_id
    -- category id represent Moving to own entity & Client Escalation
    where note_category_id in ('0a867b59-ed1f-439a-8d1b-86f262b380a4', 'e72cab9b-af9e-4f97-945d-81312001e299')
),

vitally_notes_contraction as ( -- grab contraction vitally notes data per org for each 90 days,120 days,150 days, 180 days interval.
    select
        organization_id,
        note_created_at,
        note_category_id,
        note_category_name,
        note_subject,
        note_description
    from {{ ref('vitally_notes_api') }}
    -- category id represent Contraction
    where note_category_id = 'bffe9043-761e-4ed6-bf84-37f63fd666df'
),

unioned_vitally_notes as ( -- all vitally notes for all requested categories i.e. Moving to own entity | Contraction | Client Escalation. We either use csm_context/note_description/problem_description for note_description
    select *
    from vitally_notes_entity_escalation
    union all
    select *
    from vitally_notes_contraction
),

vitally_notes_previous_3_months as ( -- for each org get previous 3 months worth of vitally notes data based on 1st day of current month.
    select
        organization_id,
        listagg(distinct note_category_name, '; ') as note_3_month_category_names,
        listagg(distinct note_subject, '; ') as note_3_month_subjects,
        listagg(distinct note_description, '; ') as note_3_month_descriptions
    from unioned_vitally_notes
    where note_created_at between date_trunc('month', current_date()) - interval '3 Months' and current_date()
    group by 1
),

vitally_notes_previous_4_months as (
    select
        organization_id,
        listagg(distinct note_category_name, '; ') as note_4_month_category_names,
        listagg(distinct note_subject, '; ') as note_4_month_subjects,
        listagg(distinct note_description, '; ') as note_4_month_descriptions
    from unioned_vitally_notes
    where note_created_at between date_trunc('month', current_date()) - interval '4 Months' and current_date()
    group by 1
),

vitally_notes_previous_5_months as (
    select
        organization_id,
        listagg(distinct note_category_name, '; ') as note_5_month_category_names,
        listagg(distinct note_subject, '; ') as note_5_month_subjects,
        listagg(distinct note_description, '; ') as note_5_month_descriptions
    from unioned_vitally_notes
    where note_created_at between date_trunc('month', current_date()) - interval '5 Months' and current_date()
    group by 1
),

vitally_notes_previous_6_months as ( -- for each org get previous 6 months worth of vitally notes data based on 1st day of current month
    select
        organization_id,
        listagg(distinct note_category_name, '; ') as note_6_month_category_names,
        listagg(distinct note_subject, '; ') as note_6_month_subjects,
        listagg(distinct note_description, '; ') as note_6_month_descriptions
    from unioned_vitally_notes
    where note_created_at between date_trunc('month', current_date()) - interval '6 Months' and current_date()
    group by 1
),

gainsight_activity_timeline as ( -- grab Moving to own entity & Client Escalation & Contraction Gainsight notes data per org for each 90 days,120 days,150 days, 180 days interval.
    select
        company.organization_id as organization_id,
        activity.activity_timeline_id as activity_timeline_id,
        activity.created_date as activity_timeline_created_at,
        activity.type_name as activity_timeline_category_name,
        activity.subject as activity_timeline_subject,
        case
            when lower(activity.type_name) = 'moving to own entity' then activity.notes_context::varchar
            when lower(activity.type_name) = 'client escalation' then activity.notes_one_line_description::varchar
            else activity.notes_plain_text::varchar
        end as activity_timeline_description
    from
        {{ ref('stg_gainsight_deel__activity_timeline') }} as activity
        left join {{ ref('stg_gainsight_deel__company') }} as company
            on company.gs_company_id = activity.gs_company_id
    where
        lower(activity.type_name) in ('moving to own entity', 'client escalation', 'non-addressable contraction', 'mass termination')
),

gainsight_activity_timeline_previous_3_months as ( -- for each org get previous 3 months worth of gainsight_activity_timeline data based on 1st day of current month.
    select
        organization_id,
        listagg(distinct activity_timeline_category_name, '; ') as activity_timeline_3_month_category_names,
        listagg(distinct activity_timeline_subject, '; ') as activity_timeline_3_month_subjects,
        listagg(distinct activity_timeline_description, '; ') as activity_timeline_3_month_descriptions
    from gainsight_activity_timeline
    where activity_timeline_created_at between date_trunc('month', current_date()) - interval '3 Months' and current_date()
    group by 1
),

gainsight_activity_timeline_previous_4_months as (
    select
        organization_id,
        listagg(distinct activity_timeline_category_name, '; ') as activity_timeline_4_month_category_names,
        listagg(distinct activity_timeline_subject, '; ') as activity_timeline_4_month_subjects,
        listagg(distinct activity_timeline_description, '; ') as activity_timeline_4_month_descriptions
    from gainsight_activity_timeline
    where activity_timeline_created_at between date_trunc('month', current_date()) - interval '4 Months' and current_date()
    group by 1
),

gainsight_activity_timeline_previous_5_months as (
    select
        organization_id,
        listagg(distinct activity_timeline_category_name, '; ') as activity_timeline_5_month_category_names,
        listagg(distinct activity_timeline_subject, '; ') as activity_timeline_5_month_subjects,
        listagg(distinct activity_timeline_description, '; ') as activity_timeline_5_month_descriptions
    from gainsight_activity_timeline
    where activity_timeline_created_at between date_trunc('month', current_date()) - interval '5 Months' and current_date()
    group by 1
),

gainsight_activity_timeline_previous_6_months as (
    select
        organization_id,
        listagg(distinct activity_timeline_category_name, '; ') as activity_timeline_6_month_category_names,
        listagg(distinct activity_timeline_subject, '; ') as activity_timeline_6_month_subjects,
        listagg(distinct activity_timeline_description, '; ') as activity_timeline_6_month_descriptions
    from gainsight_activity_timeline
    where activity_timeline_created_at between date_trunc('month', current_date()) - interval '6 Months' and current_date()
    group by 1
),

final as (
    select
        offboard.completion_month_date,
        offboard.organization_id,
        org_csm.organization_name,
        org_csm.csm,
        org_csm.account_csm_segment,
        org_csm.csm_manager,
        org_csm.account_owner,
        offboard.contract_id,
        offboard.contract_oid,
        offboard.contract_type,
        offboard.eor_type,
        offboard.eor_contract_id,
        offboard.termination_id,
        offboard.is_terminated,
        offboard.is_addressable,
        offboard.is_internal,
        offboard.is_shielded,
        offboard.end_date,
        offboard.desired_end_date,
        offboard.eor_anticipated_or_realized_end_date,
        offboard.completion_date,
        offboard.request_step_reason,
        offboard.employment_country,
        offboard.management_fee_usd,
        offboard.eor_management_commission,
        offboard.saas_revenue,
        offboard.avg_6month_saas_revenue,
        jira_3.count_3_month_jira_esc,
        jira_3.count_3_month_jira_feedback,
        jira_4.count_4_month_jira_esc,
        jira_4.count_4_month_jira_feedback,
        jira_5.count_5_month_jira_esc,
        jira_5.count_5_month_jira_feedback,
        jira_6.count_6_month_jira_esc,
        jira_6.count_6_month_jira_feedback,
        coalesce(vitally_3.note_3_month_category_names, 'Empty Category') as note_3_month_category_names,
        coalesce(vitally_3.note_3_month_subjects, 'Empty Note Subject') as note_3_month_subjects,
        coalesce(vitally_3.note_3_month_descriptions, 'Empty Note Description') as note_3_month_descriptions,
        coalesce(vitally_4.note_4_month_category_names, 'Empty Category') as note_4_month_category_names,
        coalesce(vitally_4.note_4_month_subjects, 'Empty Note Subject') as note_4_month_subjects,
        coalesce(vitally_4.note_4_month_descriptions, 'Empty Note Description') as note_4_month_descriptions,
        coalesce(vitally_5.note_5_month_category_names, 'Empty Category') as note_5_month_category_names,
        coalesce(vitally_5.note_5_month_subjects, 'Empty Note Subject') as note_5_month_subjects,
        coalesce(vitally_5.note_5_month_descriptions, 'Empty Note Description') as note_5_month_descriptions,
        coalesce(vitally_6.note_6_month_category_names, 'Empty Category') as note_6_month_category_names,
        coalesce(vitally_6.note_6_month_subjects, 'Empty Note Subject') as note_6_month_subjects,
        coalesce(vitally_6.note_6_month_descriptions, 'Empty Note Description') as note_6_month_descriptions,
        coalesce(gainsight_3.activity_timeline_3_month_category_names, 'Empty Category') as activity_timeline_3_month_category_names,
        coalesce(gainsight_3.activity_timeline_3_month_subjects, 'Empty Note Subject') as activity_timeline_3_month_subjects,
        coalesce(gainsight_3.activity_timeline_3_month_descriptions, 'Empty Note Description') as activity_timeline_3_month_descriptions,
        coalesce(gainsight_4.activity_timeline_4_month_category_names, 'Empty Category') as activity_timeline_4_month_category_names,
        coalesce(gainsight_4.activity_timeline_4_month_subjects, 'Empty Note Subject') as activity_timeline_4_month_subjects,
        coalesce(gainsight_4.activity_timeline_4_month_descriptions, 'Empty Note Description') as activity_timeline_4_month_descriptions,
        coalesce(gainsight_5.activity_timeline_5_month_category_names, 'Empty Category') as activity_timeline_5_month_category_names,
        coalesce(gainsight_5.activity_timeline_5_month_subjects, 'Empty Note Subject') as activity_timeline_5_month_subjects,
        coalesce(gainsight_5.activity_timeline_5_month_descriptions, 'Empty Note Description') as activity_timeline_5_month_descriptions,
        coalesce(gainsight_6.activity_timeline_6_month_category_names, 'Empty Category') as activity_timeline_6_month_category_names,
        coalesce(gainsight_6.activity_timeline_6_month_subjects, 'Empty Note Subject') as activity_timeline_6_month_subjects,
        coalesce(gainsight_6.activity_timeline_6_month_descriptions, 'Empty Note Description') as activity_timeline_6_month_descriptions

    from ic_eor_offboarding_org_revenue as offboard
        left join organization_csm as org_csm
            on offboard.organization_id = org_csm.organization_id
        left join jira_previous_3_months as jira_3
            on offboard.organization_id = jira_3.organization_id
        left join jira_previous_4_months as jira_4
            on offboard.organization_id = jira_4.organization_id
        left join jira_previous_5_months as jira_5
            on offboard.organization_id = jira_5.organization_id
        left join jira_previous_6_months as jira_6
            on offboard.organization_id = jira_6.organization_id
        left join vitally_notes_previous_3_months as vitally_3
            on offboard.organization_id = vitally_3.organization_id
        left join vitally_notes_previous_4_months as vitally_4
            on offboard.organization_id = vitally_4.organization_id
        left join vitally_notes_previous_5_months as vitally_5
            on offboard.organization_id = vitally_5.organization_id
        left join vitally_notes_previous_6_months as vitally_6
            on offboard.organization_id = vitally_6.organization_id
        left join gainsight_activity_timeline_previous_3_months as gainsight_3
            on offboard.organization_id = gainsight_3.organization_id
        left join gainsight_activity_timeline_previous_4_months as gainsight_4
            on offboard.organization_id = gainsight_4.organization_id
        left join gainsight_activity_timeline_previous_5_months as gainsight_5
            on offboard.organization_id = gainsight_5.organization_id
        left join gainsight_activity_timeline_previous_6_months as gainsight_6
            on offboard.organization_id = gainsight_6.organization_id
)

select *
from final
