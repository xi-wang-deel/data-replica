--alert_no_compliance_issue_for_country_in_last_8_weeks.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with
slack_user_groups as ( -- get the slack group information for country team slack groups abd extract and format the country name
    select
        user_group_id,
        lower(split(user_group_name, ' Country Team')[0]) as country,
        replace(country, ' ') as country_formatted
    from {{ ref('stg_slack_deel__user_groups') }}
    where user_group_handle ilike '%-country-team'
),

compliance_issues_by_country as ( -- returns all compliance issues, ordered from most recent for a country to oldest
    select
        issues.all_countries as country,
        s.user_group_id,
        issues.issue_id,
        issues.issue_summary,
        issues.created_at,
        row_number() over (partition by issues.all_countries order by issues.created_at desc) as row_number
    from
        {{ ref('fact_jira_issues') }} as issues
        left join slack_user_groups as s
            on lower(replace(issues.all_countries, ' ')) = s.country_formatted
    where
        issues.project_key = 'COMPSD'
        and issues.issue_type = 'Continuous Compliance - Parent'
        and issues.status_name != 'Rejected'
    order by 1
),

final as ( -- filter for countries where the last compliance issue is more than 56 days ago, return the most recent issue submitted
    select
        country,
        user_group_id,
        issue_id,
        issue_summary,
        created_at as last_compliance_issue_created_at,
        datediff(day, last_compliance_issue_created_at, current_date) as days_since_last_compliance_issue,
        round(days_since_last_compliance_issue / 7.0, 1) as weeks_since_last_compliance_issue
    from compliance_issues_by_country
    where
        days_since_last_compliance_issue > 56
        and row_number = 1
    order by country
)

select *
from final
-- this clause means that countries are only returned once every 8 weeks
where mod(days_since_last_compliance_issue, 56) between 0 and 6
