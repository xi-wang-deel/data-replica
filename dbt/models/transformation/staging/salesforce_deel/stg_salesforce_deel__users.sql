{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

select
    id as user_id,
    name,
    email,
    title,
    country,
    region_c as region,
    sub_region_c as sub_region,
    sub_department_c as sub_department,
    segment_c as segment,
    team_c as team,
    sales_lead_c as sales_lead,
    manager_c as manager,
    created_date as user_created_at,
    last_modified_date as user_last_modified_at
from {{ source('salesforce','user') }}
