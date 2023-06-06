{{
  config(
    materialized = 'incremental',
    schema = 'api_vitally',
    tags = ['vitally_api'],
    unique_key = 'user_id',
    on_schema_change = 'append_new_columns',
    full_refresh = false
  )
}}

with cte_admins as (
  select distinct
    nullif(id, '') as user_id,
    nullif(name, '') as name,
    nullif(email, '') as email,
    nullif(licensestatus, '') as license_status,
    current_timestamp as dbt_updated_at
from {{ source('api', 'vitally_api_admins') }}
where user_id not in (select user_id from {{ this }})
),

cte_user as (select distinct
    nullif(id, '') as user_id,
    nullif(name, '') as name,
    nullif(email, '') as email,
    nullif(licensestatus, '') as license_status,
    current_timestamp as dbt_updated_at
from {{ source('api', 'vitally_api_user') }}
where user_id not in (select b.user_id from cte_admins b)
)

(select 
    user_id,
    name,
    email,
    license_status,
    dbt_updated_at
from cte_admins)

union all 

(select 
    user_id,
    name,
    email,
    license_status,
    dbt_updated_at
from cte_user)
