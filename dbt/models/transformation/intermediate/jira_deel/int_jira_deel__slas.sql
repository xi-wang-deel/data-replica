-- int_jira_deel__slas.sql

{{ config(
    materialized = 'table',
    schema = 'jira_deel',
    tags = ['jira']
) }}

{% set custom_field_id_list = ('customfield_10100', 'customfield_10102', 'customfield_10119', 'customfield_10418', 'customfield_10419',
                               'customfield_10430', 'customfield_10431', 'customfield_10482', 'customfield_10490', 'customfield_10491',
                               'customfield_10492', 'customfield_10493', 'customfield_10662', 'customfield_10663', 'customfield_10664',
                               'customfield_10692', 'customfield_10693', 'customfield_11009', 'customfield_11010', 'customfield_11086',
                               'customfield_11209', 'customfield_11228', 'customfield_11229', 'customfield_11264', 'customfield_11265',
                               'customfield_11305', 'customfield_12359', 'customfield_12361', 'customfield_12432', 'customfield_12433',
                               'customfield_12445', 'customfield_12465', 'customfield_12611', 'customfield_12612', 'customfield_12619',
                               'customfield_12620', 'customfield_12621', 'customfield_12623', 'customfield_12624', 'customfield_12625',
                               'customfield_12627', 'customfield_12628', 'customfield_12629', 'customfield_12697', 'customfield_12698',
                               'customfield_12710', 'customfield_12711', 'customfield_12719', 'customfield_12740', 'customfield_12748',
                               'customfield_12749', 'customfield_12802', 'customfield_12983', 'customfield_12989', 'customfield_13411',
                               'customfield_13484', 'customfield_13513', 'customfield_14455') %}

with int_jira_changelogs as (
    select
        issue_id,
        field_updated_at
    from
        {{ ref('int_jira_deel__changelogs') }}
    where field_name = 'Status'
),

comments as (
    select
        id,
        issue_id,
        created
    from
        {{ ref('stg_jira_deel__comment') }}
),

issue_field_history as ( -- noqa: PRS
    select
        field_history.value,
        field.field_name

    from
        {{ ref('stg_jira_deel__issue_field_history') }} as field_history -- noqa: PRS
        left join {{ ref('stg_jira_deel__field') }} as field
            on field_history.field_id = field.id
    where
        field_history.field_id in {{ custom_field_id_list }}
        and field_history.is_active = true
    group by 1, 2
),

issue_multiselect_history as (
    select
        multiselect.issue_id,
        min(iff(multiselect.value = 'TPT_Breached', multiselect.time, null)) as tpt_breached_at,
        min(iff(multiselect.value = 'Pending_Requestor_Breached', multiselect.time, null)) as pending_requestor_breached_at,
        min(iff(multiselect.value = 'l3-sla-breached', multiselect.time, null)) as l3_breached_at

    from
        {{ ref('stg_jira_deel__issue_multiselect_history') }} as multiselect
    where multiselect.field_id in ('labels')
    group by 1
),

slas as (
    select
        _slas.*,
        field_history.field_name as sla_name,
        case
            when field_history.field_name = 'Total Processing Time' then multiselect.tpt_breached_at
            when field_history.field_name = 'Pending Requestor SLA' then multiselect.pending_requestor_breached_at
            when field_history.field_name = 'L3 Processing Time' then multiselect.l3_breached_at
        end as sla_breached_at

    from
        {{ ref('stg_jira_deel__sla') }} as _slas
        left join issue_field_history as field_history
            on field_history.value::string = _slas.sla_id::string
        left join issue_multiselect_history as multiselect
            on _slas.issue_id = multiselect.issue_id
),

first_status_update__and_comment_after_breach as (
    select
        _slas.issue_id,
        _slas.sla_name,
        _slas.sla_breached_at,
        min(changelogs.field_updated_at) as first_status_update_after_breach_at,
        min(comments.created) as first_comment_after_breach_at

    from
        slas as _slas
        left join int_jira_changelogs as changelogs
            on
                _slas.issue_id = changelogs.issue_id
                and _slas.sla_breached_at < changelogs.field_updated_at
        left join comments as comments
            on
                _slas.issue_id = comments.issue_id
                and _slas.sla_breached_at < comments.created
    where _slas.sla_breached_at is not null
    group by 1, 2, 3
),

final as (
    select
        _slas.issue_id,
        _slas.sla_name,
        _slas.sla_start_time,
        _slas.sla_stop_time,
        _slas.is_sla_breached,
        _slas.sla_goal_duration_hs,
        _slas.sla_remaining_time_hs,
        _slas.elapsed_time_business_hs_open,
        _slas.elapsed_time_calendar_hs_open,
        _slas.is_sla_paused,
        _slas.sla_breached_at,
        after_breach.first_status_update_after_breach_at,
        after_breach.first_comment_after_breach_at,
        rank() over (partition by _slas.issue_id, _slas.sla_name order by _slas.sla_start_time desc) as sla_interaction_order_asc,
        --filter_to_exclude_product_team_not_1st_interaction
        iff(_slas.sla_name = 'Initial product review' and sla_interaction_order_asc != 1, true, false) as is_sla_to_be_filtered

    from
        slas as _slas
        left join first_status_update__and_comment_after_breach as after_breach
            on
                _slas.issue_id = after_breach.issue_id
                and _slas.sla_name = after_breach.sla_name
                and _slas.sla_breached_at = after_breach.sla_breached_at
)

select *
from final
where is_sla_to_be_filtered = false
