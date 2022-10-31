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
    due_date,
    completed_at,
    created_at,
    tags,
    projects
from {{ ref('fact_vitally_objects') }}
