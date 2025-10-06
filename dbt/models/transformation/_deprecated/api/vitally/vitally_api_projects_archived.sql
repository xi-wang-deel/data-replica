{{
  config(
    materialized = 'incremental',
    transient = false,
    schema = 'api_vitally',
    tags = ['vitally_api'],
    unique_key = 'project_id',
    on_schema_change = 'append_new_columns',
    full_refresh = false,
    enabled = false
  )
}}


-- noqa: disable=L057
select distinct
    nullif(id, '') as project_id,
    nullif(createdat, '')::timestamp_tz as created_at,
    nullif(actualcompletiondate, '') as actual_completion_date,
    nullif(traits, '') as traits,
    nullif(ownedbyvitallyuser, '') as owned_by_vitally_user,
    nullif(archivedat, '')::timestamp_tz as archived_at,
    nullif(projectstatus, '') as project_status,
    nullif(targetstartdate, '') as target_start_date,
    nullif(organizationid, '') as organization_id,
    nullif(targetcompletiondate, '') as target_completion_date,
    nullif(projectcategoryid, '') as project_category_id,
    nullif(accountid, '') as account_id,
    nullif(durationindays, '') as duration_in_days,
    nullif(actualstartdate, '') as actual_start_date,
    nullif(account, '') as project_account,
    nullif(projectstatusid, '') as project_status_id,
    nullif(name, '') as project_name,
    nullif(ownedbyvitallyuserid, '') as owned_by_vitally_user_id,
    nullif(projectcategory, '') as project_category,
    nullif(updatedat, '')::timestamp_tz as updated_at,
    current_timestamp as dbt_updated_at
from {{ source('api', 'vitally_api_projects_archived') }}
