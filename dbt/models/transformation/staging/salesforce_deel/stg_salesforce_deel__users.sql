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
    segment_c as segment,
    team_c as team,
    sales_lead_c as sales_lead,
    manager_c as manager
from {{ source('salesforce','user') }}
