{{config({
    "schema": "salesforce",
    "tags": ["salesforce"]
  })
}}

select
    u.id as user_id,
    u.created_date as created_date,
    u.user_role_id as user_role_id,
    u.name as user_name,
    u.email as user_email,
    u.department as department,
    u.title as title,
    u.segment_c as segment,
    u.region_c as region,
    u.sales_lead_c as sales_lead,
    u.time_zone_sid_key as user_timezone,
    u.is_active as is_active
--from RAW.SALESFORCE.USER u
from {{source('salesforce','user')}} as u
order by created_date desc



