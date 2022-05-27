{{ config(
    materialized = "view",
    schema = "jira",
    tags = ["jira"]
) }}

select
    id as version_id,
    project_id as project_id,
    name as version_name,
    description as version_description,
    archived as is_archived,
    released as is_released,
    overdue as is_overdue,
    start_date,
    release_date
from
    {{ source('jira','version') }}
