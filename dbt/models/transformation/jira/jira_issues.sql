{{config(
    materialized = "table",
    schema = "jira",
    tags = ["jira"]
)}}

select
    ji.id as issue_id,
    ji.created created_at,
    ji.resolved resolved_at,
    ji.key as issue_key,
    re.name as resolution,
    pr.key as project_key,
    pr.name as project_name,
    coalesce(prio.name, 'No priority') as priority,
    sc.name as status_category,
    case
        when lower(st.name) in ('to do') then 'To Do'
        when lower(st.name) in ('work in progress') then 'In Progress'
        else st.name
    end as status_name,
    case
        when lower(it.name) in ('sub-task', 'subtask') then 'Subtask'
        else it.name
    end as issue_type
from {{source('jira','issue')}} ji
    left join {{source('jira','resolution')}} re
        on re.id = ji.resolution
    left join {{source('jira','project')}} pr
        on pr.id = ji.project
    left join {{source('jira','priority')}} prio
        on prio.id = ji.priority
    left join {{source('jira','status')}} st
        on st.id = ji.status
    left join {{source('jira','status_category')}} sc
        on sc.id = st.status_category_id
    left join {{source('jira','issue_type')}} it
        on it.id = ji.issue_type

