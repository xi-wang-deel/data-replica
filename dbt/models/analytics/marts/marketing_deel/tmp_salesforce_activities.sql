-- tmp_salesforce_activities.sql

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['salesforce'],
    materialized = 'table'
) }}

with activities as (
    select * from {{ ref('stg_salesforce_deel__tasks') }}
    union
    select * from {{ ref('stg_salesforce_deel__events') }}
),

contacts as (
    select * from {{ ref('stg_salesforce_deel__contacts') }}
),

account_contacts as (
    select
        activities.account_id,
        count(contacts.contact_id) as num_contacts
    from
        activities
        left join contacts
            on activities.who_id = contacts.contact_id
    group by 1
),

final as (
    select
        activities.*,
        lag(activities.completed_at)
            over (partition by activities.activity_owner_id, activities.account_id
                  order by activities.created_at) as last_activity_completed_at,
        datediff(minute, last_activity_completed_at, activities.created_at) as minutes_since_last_activity,
        activities.completed_at < current_timestamp as is_past,
        account_contacts.num_contacts
    from
        activities
        left join account_contacts
            on activities.account_id = account_contacts.account_id
)

select * from final
