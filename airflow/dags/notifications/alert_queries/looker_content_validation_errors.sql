select
    message as error,
    field_name,
    explore_name,
    model_name,
    look_title as content,
    look_folder_name as folder,
    team_owner_slack_group_id as slack_users_column
from

ANALYTICS.DBT_ADMIN.fact_looker_content_validation