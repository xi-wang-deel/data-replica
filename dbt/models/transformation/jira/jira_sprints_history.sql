{{config(
    materialized = "table",
    schema = "jira",
    tags = ["jira"]
)}}


with
sprint as (
        select ji.id as issue_id,
                    spr.id as sprint_id,
                    spr.start_date as sprint_start_date,
                    spr.end_date as sprint_end_date,
                    spr.name as sprint_name,
                    imh.value sprint_value,
                    bo.name as board_name,
                    count(*)
        from {{source('jira','issue')}} ji
        left join {{source('jira','issue_board')}} as ib
                on ib.issue_id= ji.id
            left join {{source('jira','board')}} as bo
                on bo.id= ib.board_id
            left join {{source('jira','sprint')}} as spr
                on spr.board_id= bo.id
            left join {{source('jira','issue_multiselect_history')}} as imh
                on imh.issue_id= ji.id
        where lower(imh.field_id) in ('customfield_10020') and sprint_value is not null
        group by 1,2,3,4,5,6,7
),

sprint2 as (
        select  s.issue_id,
                s.sprint_id,
                s.sprint_start_date,
                s.sprint_end_date,
                s.board_name,
                case when s.sprint_name is null then s.sprint_value
                    else substring(split_part(s.sprint_name, 'Sprint ', 2), 1, 3)
                end as sprint_new_name,
                count(*)
        from sprint as s
        where sprint_new_name is not null and sprint_new_name not in ('[In')
        group by 1,2,3,4,5,6

    ),

last_sprint as(
        select  s.*,
                max(TRY_CAST(s.sprint_new_name as integer)) over (partition by s.issue_id) as last_sprint,
                case when s.sprint_new_name = last_sprint then 1
                    else 0
                end as is_last_sprint
                from sprint2 as s

    ),

issue_last_status_in_sprint as(
        select
                ls.issue_id,
                ls.sprint_id,
                ls.sprint_start_date,
                ls.sprint_end_date,
                ls.board_name,
                ls.sprint_new_name,
                ls.is_last_sprint,
                ji.created_at,
                ji.resolved_at,
                ji.issue_type,
                ji.priority,
                ji.project_name,
                ji.issue_key,
                case when ji.resolved_at <= ls.sprint_end_date then 'Closed'
                     when (date(ji.created_at)<= ls.sprint_start_date
                        and  ji.resolved_at is null) then 'Open'
                     when (date(ji.created_at)<= ls.sprint_start_date
                        and  ji.resolved_at >= ls.sprint_start_date) then 'Open'
                     when (date(ji.created_at)>= ls.sprint_start_date
                        and  ji.resolved_at is null) then 'Created'
                     when (date(ji.created_at)>= ls.sprint_start_date
                        and   ji.resolved_at<= ls.sprint_end_date) then 'Created'
                end as issue_sprint_status
        from last_sprint as ls
                left join {{ ref('jira_issues') }} as ji
                            on ji.issue_id = ls.issue_id


    ),

bug_discovery as (
        select
                ifh.issue_id,
                fo.name
        from
            {{source('jira','issue_field_history')}} as ifh
            left join {{source('jira','field_option')}} as fo
                    on fo.id  = ifh.value
        where lower(ifh.field_id) in ('customfield_10079') and ifh.is_active ilike '%true%'
),

epic as (
        select  ji.id as issue_id,
                case when ep.name is null then ifh.value
                    else ep.name
                end as epic_name
        from {{source('jira','issue')}} as ji
            left join {{source('jira','epic')}} as ep
                on ep.key= ji.key
            left join {{source('jira','issue_field_history')}} as ifh
                on ifh.issue_id= ji.id
        where lower(ifh.field_id) in ('customfield_10011')
),

story_points as (
        select  ji.id as issue_id,
                round(coalesce(ifh.value,1),2) as story_points
        from {{source('jira','issue')}} as ji
            left join {{source('jira','issue_field_history')}}  as ifh
                        on ji.id = ifh.issue_id
        where lower(ifh.field_id) in ('customfield_10026') and ifh.is_active ilike '%true%'
),

commits_pr as (
        select ifh.issue_id,
                case when value is not null and value not ilike'{}' then 1
                    else 0
                end as has_code_changes
        from {{source('jira','issue_field_history')}} as ifh
        where ifh.field_id ilike '%customfield_10000%'


  ),

team_handling as (
        select  jcl.issue_id,
                max(case when jcl.field_name = 'Team Handling' then jcl.field_option_name end) as team_handling
        from {{ ref('jira_changelogs') }} as jcl
        where  jcl.field_name = 'Team Handling' and jcl.field_option_name is not null and jcl.update_is_active = 'TRUE'
        group by 1
    ),

combine as (
        select  ilsp.*,
                bd.name as bug_discovered_on,
                e.epic_name,
                com.has_code_changes,
                th.team_handling,
                case when ilsp.issue_sprint_status in ('Closed') then -(sp.story_points)
                    else sp.story_points
                end as story_points,
                case when ilsp.project_name in ('CS-DEV')
                        and ilsp.issue_type in ('Bug')
                        and com.has_code_changes = 1
                    then 'CS Bug'
                    else null
                end as type_of_bug
        from issue_last_status_in_sprint as ilsp
            left join  bug_discovery as bd
                    on ilsp.issue_id =  bd.issue_id
            left join  epic as e
                    on ilsp.issue_id =  e.issue_id
            left join  story_points as sp
                    on ilsp.issue_id =  sp.issue_id
            left join  commits_pr  as com
                    on ilsp.issue_id =  com.issue_id
            left join  team_handling as th
                    on ilsp.issue_id =  th.issue_id
    )

select *
from combine c
where c.sprint_start_date is not null
order by 1 desc, 2 desc





