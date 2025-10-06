{{
  config(
    materialized = 'incremental',
    transient = false,
    schema = 'api_vitally',
    tags = ['vitally_api'],
    unique_key = 'task_id',
    on_schema_change = 'append_new_columns',
    full_refresh = false,
    enabled = false
  )
}}

select distinct
    nullif(id, '') as task_id,
    nullif(accountid, '') as account_id,
    parse_json(replace(nullif(account, ''), 'None', 'Null')) as account,
    nullif(categoryid, '') as category_id,
    parse_json(replace(nullif(category, ''), 'None', 'Null')) as category,
    nullif(assignedtoid, '') as assigned_to,
    parse_json(replace(nullif(assignedto, ''), 'None', 'Null')) as assigned_to_detail,
    nullif(completedbyid, '') as completed_by,
    parse_json(replace(nullif(completedby, ''), 'None', 'Null')) as completed_by_detail,
    nullif(organizationid, '') as organization_id,
    nullif(externalid, '') as external_id,
    nullif(name, '') as name,
    nullif(duedate, '')::date as due_date,
    nullif(completedat, '')::timestamp_tz as completed_at,
    nullif(description, '') as description,
    parse_json(nullif(tags, '')) as tags,
    parse_json(replace(nullif(traits, ''), 'None', 'Null')) as traits,
    parse_json(replace(nullif(projects, ''), 'None', 'Null')) as projects,
    nullif(createdat, '')::timestamp_tz as created_at,
    nullif(updatedat, '')::timestamp_tz as updated_at,
    nullif(archivedat, '')::timestamp_tz as archived_at,
    current_timestamp as dbt_updated_at
from {{ source('api', 'vitally_api_tasks_archived') }}
