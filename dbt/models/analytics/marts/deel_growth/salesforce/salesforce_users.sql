-- salesforce_users.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['salesforce']
  )
}}

with users as (
    select * from {{ ref('stg_salesforce_deel__users') }}
),

final as (
    select
        u.*,
        m.name as manager_name,
        m.email as manager_email
    from
        users as u
        left join users as m
            on
                u.manager_id = m.user_id
)

select * from final
