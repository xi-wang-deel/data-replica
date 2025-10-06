-- cih_organizations_jira_issues

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'client_intelligence_hub',
    tags = ['jira']
) }}

-- Jira Issues
with jiras as (
    select * from {{ ref('fact_jira_issues') }}
),

next_jira_sla as (
    select
        issue_id,
        sla_start_time,
        sla_goal_duration_hs,
        dateadd('hour', sla_goal_duration_hs, sla_start_time) as next_sla
    from {{ ref('int_jira_deel__slas') }}
    where next_sla > current_date()
    qualify 1 = row_number() over (partition by issue_id order by next_sla asc) -- get only the next SLA date for each jira issue
),

organizations as (
    select
        issue_key,
        regexp_substr(contract_organization_id::string, '-?\\d+') as contract_org,
        regexp_substr(ea_redlining_organization_id::string, '-?\\d+') as ea_redlining_org,
        regexp_substr(opsf_org_id::string, '-?\\d+') as opsf_org
    from jiras
    where
        ea_redlining_organization_id is not null
        or contract_organization_id is not null
        or opsf_org_id is not null
),

jira_issues_org as (
    select
        issue_key,
        organization_id
    from organizations
        unpivot (organization_id for org_fields in (contract_org, ea_redlining_org, opsf_org)) as orgs
),

jira_issues as (
    select
        org.organization_id,
        fj.oshd_request_type2,
        fj.issue_key,
        fj.project_key,
        fj.issue_summary,
        fj.issue_description,
        fj.reporter_name,
        fj.assignee_name,
        initcap(fj.status_name) as status_name,
        fj.created_at as created_date,
        fj.resolved_at as resolved_date,
        njs.next_sla as sla_date,
        {{ dbt_utils.generate_surrogate_key(['org.organization_id', 'fj.issue_key']) }} as unique_key,
        fj.form_name,
        fj.issue_type,
        fj.contract_oid,
        fj.deel_user_profile_id,
        fj.employment_country,
        fj.issue_domain,
        fj.assignee_department,
        fj.assignee_direct_manager_email,
        fj.first_assigned_at,
        fj.sla_starting_timer,
        fj.first_response_time,
        fj.last_comment_date
    from jira_issues_org as org
        left join jiras as fj
            on org.issue_key = fj.issue_key
        left join next_jira_sla as njs
            on fj.issue_id = njs.issue_id
    group by all
),

--Workbench Issues
workbench_org_id as (

    select
        w.*,
        --logic to get Organization ID from multiple custom fields

        regexp_substr(w.custom_fields_details:"Organization ID"::string, '\\d+') as org_1,
        case
            when w.custom_fields_details:"Admin Link"::string like '%organizations%'
                then regexp_substr(w.custom_fields_details:"Admin Link"::string, '\\d+')
        end as org_2,
        case
            when w.custom_fields_details:"Admin Organization Profile link"::string like '%organizations%'
                then regexp_substr(w.custom_fields_details:"Admin Organization Profile link"::string, '\\d+')
        end as org_3,
        case
            when w.custom_fields_details:"Admin link"::string like '%organizations%'
                then regexp_substr(w.custom_fields_details:"Admin link"::string, '\\d+')
        end as org_4,
        regexp_substr(w.custom_fields_details:"Organisation ID"::string, '\\d+') as org_5,
        split_part(replace(replace(replace(w.custom_fields_details:"Contract OID"::string, '[', ''), ']', ''), '"', ''), ',', 0) as w_contract_id,
        cast(round(coalesce(w.organization_id, org_1, org_2, org_3, org_4, org_5, c.organization_id), 0) as string) as orgs
    from {{ ref('int_ops_workbench_tasks') }} as w
        left join {{ ref('int_contracts') }} as c
            on w_contract_id = c.contract_oid
    where
        not w.is_jira_form_mirrored
        and orgs is not null

),

workbench_issues as (
    select
        orgs as organization_id,
        null as oshd_request_type2,
        null as issue_key,
        'ops-workbench' as project_key,
        name as issue_summary,
        task_type_name as issue_description,
        initcap(replace(split_part(created_by_user_email, '@', 1), '.', ' ')) as reporter_name, --convert email into name
        initcap(replace(split_part(assignee_email, '@', 1), '.', ' ')) as assignee_name, --convert email into name
        initcap(replace(status, '_', ' ')) as status_name,
        created_at as created_date,
        completed_at as resolved_date,
        dateadd('seconds', sla_time_seconds, created_at) as sla_date,
        cast(task_id as string) as unique_key,
        null as form_name,
        null as issue_type,
        null as contract_oid,
        null as deel_user_profile_id,
        country_name as employment_country,
        null as issue_domain,
        null as assignee_department,
        null as assignee_direct_manager_email,
        null as first_assigned_at,
        null as sla_starting_timer,
        null as first_response_time,
        null as last_comment_date
    from workbench_org_id
),

zendesk_issues as (

    select
        cast(round(coalesce(requester.profile_organization_id, t.ticket_linked_organization_id), 0) as string) as organization_id,
        cast(t.zd_rc_0_domain as string) as oshd_request_type2,
        cast(t.ticket_id as string) as issue_key,
        'zendesk' as project_key,
        t.subject as issue_summary,
        t.zd_rc_0 as issue_description,
        requester.name as reporter_name,
        assignee.name as assignee_name,
        initcap(t.status) as status_name,
        (to_char(to_date(t.created_at), 'YYYY-MM-DD')) as created_date,
        (to_char(to_date(t.solved_at), 'YYYY-MM-DD')) as resolved_date,
        null as sla_date,
        cast(issue_key as string) as unique_key,
        null as form_name,
        null as issue_type,
        null as contract_oid,
        null as deel_user_profile_id,
        t.employee_country as employment_country,
        null as issue_domain,
        null as assignee_department,
        null as assignee_direct_manager_email,
        null as first_assigned_at,
        null as sla_starting_timer,
        null as first_response_time,
        null as last_comment_date
    from {{ ref('int_zendesk_support_deel__tickets') }} as t
        left join {{ ref('int_zendesk_support_deel__users') }} as assignee
            on t.assignee_id = assignee.user_id
        left join {{ ref('int_zendesk_support_deel__users') }} as requester
            on t.requester_id = requester.user_id
    where
        (t.via_channel_category <> 'internal' or t.via_channel_category is null)
        and t.outbound_inbound = 'inbound_ticket' and t.status = 'deleted' = false
    group by all
),

final as (
    select * from jira_issues
    union all
    select * from workbench_issues
    union all
    select * from zendesk_issues
)

select *
from final
where organization_id is not null
