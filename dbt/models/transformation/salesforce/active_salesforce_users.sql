{{config({
    "schema": "salesforce",
    "tags": ["salesforce"]
  })
}}

select
    u.user_id,
    u.created_date as created_date,
    u.manager_id as manager_id,
    u.user_role_id as user_role_id,
    u.name as user_name,
    u.email as user_email,
    u.title as title,
    u.team_c as team,
    u.department as department,
    u.segment_c as segment,
    u.region_c as region,
    u.sales_lead_c as sales_lead,
    u.time_zone_sid_key as user_timezone,
    u.is_active as is_active
from 
    {{ ref('sf_users_snapshot') }} as u
where u.dbt_valid_to is null
order by 1





