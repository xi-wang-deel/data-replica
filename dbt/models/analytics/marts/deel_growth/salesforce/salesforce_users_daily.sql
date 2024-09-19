-- salesforce_users_daily.sql

{{ config(
    materialized = 'table',
    schema = 'salesforce',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['salesforce']
  )
}}

with users as (
    select * from {{ ref('int_salesforce_users_daily') }}
),

final as (
    select
        u.*,
        m.name as manager_name
    from
        users as u
        left join users as m
            on
                u.manager_id = m.user_id
                and u.partition_date = m.partition_date
)

select * from final
