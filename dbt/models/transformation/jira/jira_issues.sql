{{config(
    materialized = "table",
    schema = "jira",
    tags = ["jira"]
)}}

select
    ji.id as issue_id,
    ji.created created_at,
    ji.key as issue_key,
    re.name as resolution,
    ji.resolved resolved_at,
    pr.key as project_key,
    pr.name as project_name,
    --coalesce(spr.name, 'No Sprint') as sprint_name,
    u.name as user_name,
    --fi.name as field_name,
    --date(ifh.time) as field_updated_at,
    --ifh.value as field_value_updated, --to be erased post test
    --fo.name as field_option_name,
    --case
       -- when lower(ifh.field_id) in ('customfield_10026') then ifh.value
       -- else 0
    --end as story_points_value,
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
    left join {{source('jira','user')}} u
        on u.id = ji.assignee
    --left join {{source('jira','issue_field_history')}} ifh
       --- on ji.id = ifh.issue_id
    --left join {{source('jira','field_option')}} fo
    --    on CAST(fo.id as int) = TRY_CAST(ifh.value as INTEGER)
    --left join {{source('jira','field')}} fi
      --  on fi.id = ifh.field_id
    --left join {{source('jira','issue_board')}} ib
     --   on ib.issue_id= ji.id
    --left join {{source('jira','board')}} bo
     --   on bo.id= ib.board_id
    --left join {{source('jira','sprint')}} spr
     --   on spr.board_id= bo.id
    --left join {{source('jira','epic')}} epi
      --  on epi.key= ji.key

