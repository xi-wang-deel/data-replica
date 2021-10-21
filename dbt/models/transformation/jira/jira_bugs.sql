{{config(
    materialized = "table",
    schema = "jira",
    tags = ["jira"]
)}}


with base as (
    select ji.issue_id,
           ji.created_at,
           ji.resolved_at,
           ji.project_name,
           jcl.field_name,
           jcl.field_updated_at,
           jcl.field_option_name,
           jcl.status_update
    from {{ ref('jira_issues') }} ji
    join {{ ref('jira_changelogs') }} jcl on jcl.issue_id = ji.issue_id
    where ji.project_name in ('CS-DEV')
    and ((jcl.field_name = 'Status' and jcl.status_update = 'Escalated') or (jcl.field_name = 'Team Handling'))

),

pivot as (
            select b.issue_id,
                   b.created_at,
                   max(case when b.field_name = 'Status' then b.status_update end) as status,
                    max(case when b.field_name = 'Team Handling' then b.field_option_name end) as team_handling
                    from base b
                    where (b.field_option_name in ( 'Admin Team', 'Contract Team', 'EOR Team', 'Integrations Team',  'Payments Team',  'DEV')) OR (b.status_update in ('Escalated'))
                    group by 1,2
        ),

main as (
    select
           p.issue_id,
           p.created_at,
           case
                when team_handling = 'Contract Team' then 'CS-DEV Contracts'
                when team_handling = 'EOR Team'  then 'CS-DEV EOR'
                when team_handling = 'Admin Team'  then 'CS-DEV Admin'
                when team_handling = 'Integrations Team'  then 'CS-DEV Integrations'
                when team_handling = 'Payments Team'  then 'CS-DEV Payments'
                else null
           end as bug_type
           --count(*) as total
    from pivot p
    where p.status is not null
    --group by 1,2
),


admin as (
    select
    ji.issue_id,
    ji.created_at,
    --'Contracts' as type,
            case
                when ji.project_name in ('Contracts') then 'Contracts'
                when ji.project_name in ('Product-EOR' ,'PRODUCT-EOR', 'EOR-Employee App', 'EOR Service Desk')  then 'EOR'
                when ji.project_name in ('Admin Dashboard')  then 'Admin'
                when ji.project_name in ('Product-Integrations')  then 'Integrations'
                when ji.project_name in ('Payments')  then 'Payments'
                else null
           end as bug_type
           --count(*) as total
    from {{ ref('jira_issues') }} ji
    --where ji."fields__project__name"  in ('Contracts')
    where ji.issue_type = 'Bug'
    --group by 1,2
),

combined as (
    select * from main
    union all
    select * from admin
)

select * from
combined --where week > CURRENT_DATE() - interval '6 month'