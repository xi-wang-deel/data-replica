-- alert_looker_content_validation_errors_weekly_report.sql


{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}


with error_summary as (
    select
        coalesce(team_owner, 'unknown-team') as team_owner,
        count(*) as error_count
    from
        {{ ref('fact_looker_content_validation') }}
    group by
        coalesce(team_owner, 'unknown-team')
),

total_errors as (
    select
        'Total Content Validation Errors' as team_owner,
        sum(error_count) as error_count
    from
        error_summary
)

select
    team_owner,
    error_count,
    round(error_count * 100.0 / sum(error_count) over (), 2) as percentage_of_total
from
    error_summary
union all
select
    team_owner,
    error_count,
    100.0 as percentage_of_total
from
    total_errors
order by
    error_count desc
