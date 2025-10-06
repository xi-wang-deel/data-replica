-- fact_jira_sprints_history.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['jira'],
) }}

with status_snapshot as (
    select
        changelogs.issue_id,
        changelogs.field_updated_at as valid_from,
        coalesce(lead(changelogs.field_updated_at)
            over (partition by changelogs.issue_id, changelogs.field_name order by changelogs.field_updated_at asc), current_timestamp) as valid_to,
        changelogs.field_value_name as status_update

    from
        {{ ref('base_jira_deel__field_history') }} as changelogs
    where changelogs.field_name in ('Status')
    order by 1, 2 desc
),

final as (
    select distinct
        -- IDs
        spr_h.sprint_history_pk_id,
        spr_h.issue_id,
        spr_h.sprint_id,

        -- Strings
        spr_h.sprint_name,
        spr_h.sprint_name_or_current,
        spr_h.sprint_goal,
        spr_h.issue_sprint_status_closed,
        spr_h.issue_sprint_status_open,
        spr_h.issue_sprint_status_created,
        status_b.status_update as status_beginning_sprint,
        status_e.status_update as status_end_sprint,

        -- Booleans
        spr_h.is_last_sprint,
        spr_h.issue_added_during_sprint,

        -- Numerics
        spr_h.diff_to_newest_sprint,

        --Dates

        -- Timestamps
        spr_h.sprint_start_date,
        spr_h.sprint_end_date,
        spr_h.sprint_complete_date

        -- Semi-structured data

    from
        {{ ref('int_jira_deel__sprints_history') }} as spr_h
        left join status_snapshot as status_b
            on
                spr_h.issue_id = status_b.issue_id
                and spr_h.sprint_start_date between status_b.valid_from and status_b.valid_to
        left join status_snapshot as status_e
            on
                spr_h.issue_id = status_e.issue_id
                and spr_h.sprint_complete_date between status_e.valid_from and status_e.valid_to
)

select *
from final
