{{ config({
    "schema": "salesforce",
    "tags": ["salesforce"]
  })
}}

select
    u.id as user_id,
    u.created_date as created_date,
    u.manager_id as manager_id,
    manager.name as manager_name,
    u.user_role_id as user_role_id,
    u.name as user_name,
    u.email as user_email,
    u.title as title,
    u.team_c as team,
    u.department as department,
    u.sub_department_c as sub_department,
    u.segment_c as segment,
    u.region_c as region,
    u.sub_region_c as sub_region,
    u.sales_lead_c as sales_lead,
    u.time_zone_sid_key as user_timezone,
    u.is_active as is_active

from 
    {{ source('salesforce','user') }} as u
left join {{ source('salesforce','user') }} as manager
on manager.id = u.manager_id

order by 1
