-- int_jira_deel__slas.sql

{{ config(
    materialized = 'table',
    schema = 'jira_deel',
    tags = ['jira']
) }}

{% set custom_field_id_list = ('customfield_10100', 'customfield_10102', 'customfield_10119', 'customfield_10418', 'customfield_10419', 'customfield_10430', 'customfield_10431', 'customfield_10482', 'customfield_10490', 'customfield_10491', 'customfield_10492', 'customfield_10493', 'customfield_10662', 'customfield_10663', 'customfield_10664', 'customfield_10692', 'customfield_10693', 'customfield_11009', 'customfield_11010', 'customfield_11086', 'customfield_11209', 'customfield_11228', 'customfield_11229', 'customfield_11264', 'customfield_11265', 'customfield_11305', 'customfield_12359', 'customfield_12361', 'customfield_12432', 'customfield_12433', 'customfield_12445', 'customfield_12465', 'customfield_12611', 'customfield_12612', 'customfield_12619', 'customfield_12620', 'customfield_12621', 'customfield_12623', 'customfield_12624', 'customfield_12625', 'customfield_12627', 'customfield_12628', 'customfield_12629', 'customfield_12697', 'customfield_12698', 'customfield_12710', 'customfield_12711', 'customfield_12719', 'customfield_12740', 'customfield_12748', 'customfield_12749', 'customfield_12802', 'customfield_12983', 'customfield_12989', 'customfield_13411', 'customfield_13484', 'customfield_13513') %}

with int_jira_changelogs as (
    select
        jc.issue_id,
        jc.field_updated_at

    from
        {{ ref('int_jira_deel__changelogs') }} as jc
    where jc.field_name = 'Status'
),

comments as (
    select
        id,
        issue_id,
        created
    from {{ ref('stg_jira_deel__comment') }}
),

issue_field_history as ( -- noqa: PRS
    select
        ifh.value,
        fd.field_name

    from
        {{ ref('stg_jira_deel__issue_field_history') }} as ifh -- noqa: PRS
        left join {{ ref('stg_jira_deel__field') }} as fd
            on fd.id = ifh.field_id
    where ifh.field_id in {{ custom_field_id_list }}
        and ifh.is_active = true
    group by 1, 2
),

issue_multiselect_history as (
    select
        imh.issue_id,
        min(iff(imh.value = 'TPT_Breached', imh.time, null)) as tpt_breached_at,
        min(iff(imh.value = 'Pending_Requestor_Breached', imh.time, null)) as pending_requestor_breached_at,
        min(iff(imh.value = 'l3-sla-breached', imh.time, null)) as l3_breached_at

    from
        {{ ref('stg_jira_deel__issue_multiselect_history') }} as imh
    where imh.field_id in ('labels')
    group by 1
),

slas as (
    select
        sla.*,
        ifh.field_name as sla_name,
        case
            when ifh.field_name = 'Total Processing Time' then imh.tpt_breached_at
            when ifh.field_name = 'Pending Requestor SLA' then imh.pending_requestor_breached_at
            when ifh.field_name = 'L3 Processing Time' then imh.l3_breached_at
        end as sla_breached_at

    from
        {{ ref('stg_jira_deel__sla') }} as sla
        left join issue_field_history as ifh
            on ifh.value::string = sla.sla_id::string
        left join issue_multiselect_history as imh
            on imh.issue_id = sla.issue_id
),

first_status_update__and_comment_after_breach as (
    select
        sla.issue_id,
        sla.sla_name,
        sla.sla_breached_at,
        min(jc.field_updated_at) as first_status_update_after_breach_at,
        min(co.created) as first_comment_after_breach_at

    from
        slas as sla
        left join int_jira_changelogs as jc
            on jc.issue_id = sla.issue_id
            and jc.field_updated_at > sla.sla_breached_at
        left join comments as co
            on co.issue_id = sla.issue_id
            and co.created > sla.sla_breached_at
    where sla.sla_breached_at is not null
    group by 1, 2, 3
),

final as (
    select
        sla.issue_id,
        sla.sla_name,
        sla.sla_start_time,
        sla.sla_stop_time,
        sla.is_sla_breached,
        sla.sla_goal_duration_hs,
        sla.sla_remaining_time_hs,
        sla.elapsed_time_business_hs_open,
        sla.elapsed_time_calendar_hs_open,
        sla.is_sla_paused,
        sla.sla_breached_at,
        fs.first_status_update_after_breach_at,
        fs.first_comment_after_breach_at,
        rank() over (partition by sla.issue_id, sla.sla_name order by sla.sla_start_time desc) as sla_interaction_order_asc,
        iff(sla.sla_name = 'Initial product review' and sla_interaction_order_asc != 1, true, false) as is_sla_to_be_filtered --filter_to_exclude_product_team_not_1st_interaction

    from
        slas as sla
        left join first_status_update__and_comment_after_breach as fs
            on fs.issue_id = sla.issue_id
            and fs.sla_name = sla.sla_name
            and fs.sla_breached_at = sla.sla_breached_at
)

select *
from final
where is_sla_to_be_filtered = false