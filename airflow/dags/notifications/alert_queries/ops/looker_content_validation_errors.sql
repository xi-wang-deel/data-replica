select
    message as error,
    field_name,
    explore_name,
    model_name,
    element_path,
    element_title,
    folder_name as folder,
    element_view_count,
    element_favorite_count,
    data_owner_email as data_team_owner,
    iff(team_owner_slack_group_id is null, 'S07B78KCQCT', team_owner_slack_group_id) as slack_users_column
from

ANALYTICS.DBT_ADMIN.fact_looker_content_validation
where team_owner_slack_group_id is null


