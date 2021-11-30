{{config(
    materialized = "table",
    schema = "jira",
    tags = ["jira"]
)}}


with
sprint as (
    select
        ji.id as issue_id,
        spr.id as sprint_id,
        spr.start_date as sprint_start_date,
        spr.end_date as sprint_end_date,
        spr.name as sprint_name,
        imh.value as sprint_value,
        bo.name as board_name,
        count(*) as count
    from
        {{ source('jira','issue') }} ji
        left join {{ source('jira','issue_board') }} as ib
            on ib.issue_id= ji.id
        left join {{ source('jira','board') }} as bo
            on bo.id= ib.board_id
        left join {{ source('jira','sprint') }} as spr
            on spr.board_id= bo.id
        left join {{ source('jira','issue_multiselect_history') }} as imh
            on imh.issue_id= ji.id
    where
        lower(imh.field_id) in ('customfield_10020')
        and sprint_value is not null
    group by 1,2,3,4,5,6,7
),

sprint2 as (
    select
        s.issue_id,
        s.sprint_id,
        s.sprint_start_date,
        s.sprint_end_date,
        s.board_name,
        case
            when s.sprint_name is null then s.sprint_value
            else substring(split_part(s.sprint_name, 'Sprint ', 2), 1, 3)
        end as sprint_new_name,
        count(*) as count
    from sprint as s
    where
        sprint_new_name is not null
        and sprint_new_name not in ('[In')
    group by 1,2,3,4,5,6
),

last_sprint as (
    select
        s.*,
        max(try_cast(s.sprint_new_name as integer)) over (partition by s.issue_id) as last_sprint,
        case
            when s.sprint_new_name = last_sprint then 1
            else 0
        end as is_last_sprint
    from sprint2 as s
),

issue_last_status_in_sprint as (
    select
        ls.issue_id,
        ls.sprint_id,
        ls.sprint_start_date,
        ls.sprint_end_date,
        ls.board_name,
        case
            when ls.sprint_new_name in (' ') then null
            else try_cast(ls.sprint_new_name as integer)
        end as sprint_new_name,
        ls.is_last_sprint,
        ji.created_at,
        ji.resolved_at,
        ji.issue_type,
        ji.priority,
        ji.project_name,
        ji.issue_key,
        case
            when ji.resolved_at <= ls.sprint_end_date
            and ji.resolved_at >= ls.sprint_start_date
            then 'Closed'
        end as issue_sprint_status_closed,
        case
            when (ji.created_at <= ls.sprint_start_date
                and ji.resolved_at is null
                and current_date() > ls.sprint_start_date)
                then 'Open'
            when (ji.created_at <= ls.sprint_start_date
                and ji.resolved_at >= ls.sprint_start_date
                and ji.resolved_at >= ls.sprint_end_date)
                then 'Open'
            when (ji.created_at >= ls.sprint_start_date
                and ji.created_at <= ls.sprint_end_date
                and ji.resolved_at >= ls.sprint_end_date )
                then 'Open'
        end as issue_sprint_status_open,
        case
        when (ji.created_at between ls.sprint_start_date
            and ls.sprint_end_date)
            then 'Created'
        end as issue_sprint_status_created
    from
        last_sprint as ls
        left join {{ ref('jira_issues') }} as ji
            on ji.issue_id = ls.issue_id
    where ls.sprint_new_name not in ('')
),

combine as (
    select
        ilsp.*,
        max(case when ilsp.sprint_start_date is not null and ilsp.sprint_start_date < current_date then try_cast(ilsp.sprint_new_name as integer) end) over() as max_sprint,
        (max_sprint - try_cast(ilsp.sprint_new_name as integer)) as diff_to_newest_sprint
    from issue_last_status_in_sprint as ilsp
)

select
        {{ dbt_utils.surrogate_key(['c.issue_id', 'c.sprint_id', 'c.sprint_new_name']) }} as sprint_history_pk_id,
        *
from combine c
where c.sprint_start_date is not null
    and (c.issue_sprint_status_open is not null
    or c.issue_sprint_status_closed is not null
    or c.issue_sprint_status_created is not null)
order by 1 desc, 2 desc




