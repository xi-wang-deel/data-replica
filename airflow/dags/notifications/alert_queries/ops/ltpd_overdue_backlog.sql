with ltpd_issues as ( -- retrieves LTPD issues with due dates and overdue calculations
    select
        issue_id,
        assignee_name,
        assignee_email,
        concat('https://letsdeel.atlassian.net/browse/', issue_key) as jira_issue_link,
        due_date,
        datediff(day, due_date, current_date()) as days_past_due_date
    from
        analytics.jira.fact_jira_issues ji
    where
        project_key = 'LTPD'
        and status_name in (
            'BACKLOG',
            'In Progress',
            'To Do',
            'DELAYED',
            'Review Stage'
        )
        and legal_request_type in (
            'Story',
            'Subtask',
            'Task'
        )
),

slack_users as ( -- retrieves Slack user information for linking with Jira issues
    select
        slack_user_id,
        profile_email
    from
        transformation.stg_slack_deel.stg_slack_deel__users
),

final as ( -- combines LTPD issues with Slack user information
    select
        li.issue_id,
        su.slack_user_id,
        li.due_date,
        li.days_past_due_date,
        li.jira_issue_link,
        li.assignee_name

    from
        ltpd_issues li
        left join slack_users su on li.assignee_email = su.profile_email
    where
        days_past_due_date >= 0
    order by
        days_past_due_date
)

select *
from final
