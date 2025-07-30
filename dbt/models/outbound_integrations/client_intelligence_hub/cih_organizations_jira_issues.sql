-- cih_organizations_jira_issues

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'client_intelligence_hub',
    tags = ['client_intelligence_hub']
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
        cast(contract_organization_id as string) as contract_org,
        cast(ea_redlining_organization_id as string) as ea_redlining_org,
        cast(opsf_org_id as string) as opsf_org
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
        fj.status_name,
        fj.created_at as created_date,
        fj.resolved_at as resolved_date,
        njs.next_sla as sla_date,
        {{ dbt_utils.generate_surrogate_key(['org.organization_id', 'fj.issue_key']) }} as unique_key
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
        split_part(replace(replace(replace(w.custom_fields_details:"Contract OID"::string, '[', ''), ']', ''), '"', ''), ',', 0) as w_contract_id,
        cast(coalesce(org_1, org_2, org_3, org_4, c.organization_id) as string) as organization_id
    from {{ ref('fact_ops_workbench_tasks') }} as w
        left join {{ ref('int_contracts') }} as c
            on w_contract_id = c.contract_oid
    where
        not w.is_jira_form_mirrored
        and organization_id is not null

),

workbench_issues as (
    select
        organization_id,
        '' as issue_key,
        '' as oshd_request_type2,
        'ops-workbench' as project_key,
        name as issue_summary,
        description as issue_description,
        created_by_user_email as reporter_name,
        assignee_email as assignee_name,
        status as status_name,
        created_at as created_date,
        completed_at as resolved_date,
        dateadd('seconds', sla_time_seconds, created_at) as sla_date,
        cast(task_id as string) as unique_key
    from workbench_org_id
),

--todo add Zendesk Issues

final as (
    select * from jira_issues
    union all
    select * from workbench_issues
)

select *
from final
