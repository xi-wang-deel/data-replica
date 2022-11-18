{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['hourly']
  )
}}

select
    vitally_object_id,
    organization_id,
    category_id,
    assignee_id,
    assignee_name,
    assignee_email,
    category_name,
    type,
    vitally_link,
    title,
    description,
    tags,
    project_name,
    due_date,
    completed_date,
    created_at
from {{ ref('fact_vitally_objects') }}
