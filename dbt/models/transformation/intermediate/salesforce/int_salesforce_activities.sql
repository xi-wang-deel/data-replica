-- int_salesforce_activities

{{ config(
    schema = 'salesforce',
    tags = ['salesforce'],
    materialized = 'incremental',
    transient = false,
    unique_key = 'activity_id',
    on_schema_change = 'sync_all_columns'
) }}

with tasks as (
    select *
    from {{ ref('stg_salesforce_deel__tasks') }}
    {% if is_incremental() %}
        where last_modified_at >= (select max(last_modified_at) from {{ this }}) -- noqa
    {% endif %}
),

events as (
    select *
    from {{ ref('stg_salesforce_deel__events') }}
    {% if is_incremental() %}
        where last_modified_at >= (select max(last_modified_at) from {{ this }}) -- noqa
    {% endif %}
),

activities as (
    select * from tasks
    union
    select * from events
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

users as (
    select * from {{ ref('stg_salesforce_deel__users') }}
),

final as (
    select
        activities.*,
        users.sales_role as activity_owner_role,
        contacts.contact_id,
        leads.lead_id,
        opportunities.opportunity_id,
        contacts.contact_id is not null as has_contact,
        activities.completed_at < current_timestamp as is_past
    from
        activities
        left join contacts
            on activities.who_id = contacts.contact_id
        left join leads
            on activities.who_id = leads.lead_id
        left join opportunities
            on activities.what_id = opportunities.opportunity_id
        left join users
            on activities.activity_owner_id = users.user_id
)

select * from final
