-- fact_deel_engage_user_activity_daily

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
        organization_id,
        reporting_date,
        hris_organization_user_id,
        action,
        count_number_actions,
        module
    from {{ ref('int_deel_engage_user_activity_daily') }}

)

select *
from final
