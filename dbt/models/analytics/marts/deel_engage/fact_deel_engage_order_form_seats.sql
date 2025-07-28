--- fact_deel_engage_order_form_seats
{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        unique_key,
        date,
        organization_id,
        total_seats
    from {{ ref('int_deel_engage_order_form_seats') }}
)

select *
from final
