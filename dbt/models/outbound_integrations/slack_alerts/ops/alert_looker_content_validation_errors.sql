-- alert_looker_content_validation_errors.sql


{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

select
    message as error,
    data_owner_email as data_team_owner,
    element_view_count,
    element_favorite_count,
    folder_name as folder,
    element_path,
    element_title,
    field_name,
    explore_name,
    model_name,
    iff(team_owner_slack_group_id is null, 'S07B78KCQCT', team_owner_slack_group_id) as slack_users_column

from
    {{ ref('fact_looker_content_validation') }}
order by element_view_count desc
