{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr']
) }}
select
    *
from
    {{ ref('stg_deel_hr__usage') }}