{{
  config(
    materialized = 'incremental',
    schema = 'api_vitally',
    tags = ['vitally_api'],
    unique_key = 'task_id',
    on_schema_change = 'append_new_columns',
    full_refresh = false
  )
}}

select distinct
    nullif(id, '') as task_id,
    nullif(accountid, '') as account_id,
    nullif(categoryid, '') as category_id,
    nullif(assignedtoid, '') as assigned_to,
    nullif(completedbyid, '') as completed_by,
    nullif(organizationid, '') as organization_id,
    nullif(externalid, '') as external_id,
    nullif(name, '') as name,
    nullif(duedate, '')::date as due_date,
    nullif(completedat, '')::timestamp_tz as completed_at,
    nullif(description, '') as description,
    nullif(archivedat, '')::timestamp_tz as archived_at,
    parse_json(nullif(tags, '')) as tags,
    parse_json(replace(nullif(traits, ''), 'None', 'Null')) as traits,
    parse_json(replace(nullif(projects, ''), 'None', 'Null')) as projects,
    nullif(createdat, '')::timestamp_tz as created_at,
    nullif(updatedat, '')::timestamp_tz as updated_at,
    current_timestamp as dbt_updated_at
from {{ source('api', 'vitally_api_tasks_archived') }}