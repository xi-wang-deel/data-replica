-- int_deel_engage_deel_org_chart.sql

{{
  config(
    materialized = 'table',
    unique_key = 'engage_org_profile_id',
    schema = 'deel_engage',
    tags = ['daily']
  )
}}

with final as (
    select *
    from {{ ref('int_deel_engage_deel_org_chart_daily') }}
    where inserted_date = current_date
)

select *
from final
