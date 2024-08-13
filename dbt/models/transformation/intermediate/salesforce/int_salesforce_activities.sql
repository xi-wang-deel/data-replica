-- salesforce_activities

{{ config(
    schema = 'salesforce',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['salesforce'],
    materialized = 'view',
) }}

with activities as (
    select * from {{ ref('stg_salesforce_deel__tasks') }}
    union
    select * from {{ ref('stg_salesforce_deel__events') }}
),

contacts as (
    select * from {{ ref('stg_salesforce_deel__contacts') }}
),

leads as (
    select * from {{ ref('stg_salesforce_deel__leads') }}
),

opportunities as (
    select * from {{ ref('stg_salesforce_deel__opportunities') }}
),

final as (
    select
        activities.*,
        contacts.contact_id,
        leads.lead_id,
        opportunities.opportunity_id,
        contacts.contact_id is not null as has_contact,

        lag(activities.completed_at)
            over (
                partition by activities.activity_owner_id, activities.account_id
                order by activities.created_at
            ) as last_activity_completed_at,
        datediff(minute, last_activity_completed_at, activities.created_at) as minutes_since_last_activity_completed,
        lag(activities.activity_date)
            over (
                partition by activities.account_id
                order by activities.activity_date
            ) as last_activity_date,
        datediff(days, last_activity_completed_at, activities.created_at) as days_since_last_activity_date,
        activities.completed_at < current_timestamp as is_past
    from
        activities
        left join contacts
            on activities.who_id = contacts.contact_id
        left join leads
            on activities.who_id = leads.lead_id
        left join opportunities
            on activities.what_id = opportunities.opportunity_id
)

select * from final
