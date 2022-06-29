{{ config({
    "schema": "spekit",
    "tags": ["daily", "spekit"]
  })
}}

select distinct
    user_id_custom_sql_query_1_ as user_id,
    first_name,
    last_name,
    user_email,
    user_teams
from
  {{ source('spekit', 'product_usage_views') }}

union

select distinct
    user_id_ as user_id,
    first_name_ as first_name,
    last_name_ as last_name,
    user_email_ as user_email,
    user_teams_ as user_teams
from
  {{ source('spekit', 'product_usage_searches') }}