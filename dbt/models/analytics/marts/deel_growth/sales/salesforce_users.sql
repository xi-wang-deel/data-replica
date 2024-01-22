-- salesforce_users.sql

{{ config(
    materialized = 'view',
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['salesforce']
  )
}}

with final as (
    select
        {{ dbt_utils.star(from=ref('salesforce_users_daily'), except=['partition_date']) }} --noqa
    from {{ ref('salesforce_users_daily') }}
    where partition_date = max_partition_date
)

select * from final
