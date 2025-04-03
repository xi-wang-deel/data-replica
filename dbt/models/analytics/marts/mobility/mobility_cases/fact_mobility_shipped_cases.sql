-- fact_mobility_shipped_cases

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'case_shipment_id',
    tags = ['hourly', 'mobility']
  )
}}

select *
from {{ ref('int_mobility_shipped_cases') }}
