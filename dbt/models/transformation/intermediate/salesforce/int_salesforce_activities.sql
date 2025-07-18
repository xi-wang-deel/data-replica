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
    select {{ dbt_utils.star(from=ref('stg_salesforce_deel__tasks'), except=['description']) }}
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
    union distinct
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
    select * from {{ ref('int_salesforce_users_daily') }}
),

account_users as (
    select * from {{ ref('int_account_users') }}
),

auto_reply_keywords as (
    select * from {{ ref('auto_reply_email_keywords') }}
),

account_users_activities as (
    select
        a.activity_id,
        max(case
            when auc.contact_id is not null then auc.account_user_id
            when aul.lead_id is not null then aul.account_user_id
        end) as account_user_id
    from activities as a
        left join account_users as aul on a.who_id = aul.lead_id
        left join account_users as auc on a.who_id = auc.contact_id
    group by 1
),

final as (
    select
        activities.*,
        exists(select 1 from auto_reply_keywords as k where activities.subject ilike '%' || k.keyword || '%') as is_auto_reply,
        users.sales_role as activity_owner_role,
        users.role_group as activity_owner_role_group,
        contacts.contact_id,
        leads.lead_id,
        opportunities.opportunity_id,
        contacts.contact_id is not null as has_contact,
        -- Note: is_past is due to be deprecated as it's not stable with incremental refreshes, use
        -- activities.completed_at < current_timestamp instead
        activities.completed_at < current_timestamp as is_past,
        account_users_activities.account_user_id
    from
        activities
        left join contacts
            on activities.who_id = contacts.contact_id
        left join leads
            on activities.who_id = leads.lead_id
        left join opportunities
            on activities.what_id = opportunities.opportunity_id
        left join users
            on
                activities.activity_owner_id = users.user_id
                and activities.created_at::date - interval '1 day' = users.partition_date
        left join account_users_activities
            on activities.activity_id = account_users_activities.activity_id
)

select * from final
