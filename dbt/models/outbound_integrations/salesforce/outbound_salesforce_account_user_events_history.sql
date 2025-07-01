-- outbound_salesforce_account_user_events_history

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    on_schema_change = 'sync_all_columns',
    tags = ['salesforce']
) }}

with account_users as (
    select * from {{ ref('int_account_users') }}
    where has_excluded_email_domain = false -- only include users with accepted email domains
),

-- all user events
incoming_events as (
    select * from {{ ref('int_lead_scoring_events') }}
    {% if is_incremental() %} --noqa
        where event_at > dateadd('day', -1, (select max(event_at)::date from {{ this }})) -- noqa
    {% endif %}
),

final as (
    select
        ie.unique_key,
        iff(au.contact_id is null, au.lead_id, null) as lead_id,
        au.contact_id,
        ie.event_action,
        ie.event_category,
        iff(ie.event_label like ('https://www.deel.com/%'), parse_url(ie.event_label, 1):path::string, ie.event_label) as event_label,
        ie.event_engagement_level,
        ie.event_products_of_interest as primary_product_code,
        ie.event_score,
        to_varchar(ie.event_at, 'yyyy-MM-ddTHH:mi:ss.000000Z') as event_at,
        current_timestamp as updated_at
    from incoming_events as ie
        inner join account_users as au
            on ie.account_user_id = au.account_user_id
)

select * from final
