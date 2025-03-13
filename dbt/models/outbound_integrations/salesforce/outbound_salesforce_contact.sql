-- outbound_salesforce_contact.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'contact_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    tags = ['daily']
) }}

with contacts as (
    select *
    from {{ ref('int_account_users_enriched') }}
    where
        contact_id is not null
        and account_user_last_marketing_qualified_at is not null
    {% if is_incremental() %} --noqa
        and account_user_last_marketing_qualified_at >= (select max(updated_at::date) from {{ this }}) --noqa
    {% endif %} --noqa
),

final as (
    select
        contact_id,
        to_varchar(account_user_last_marketing_qualified_at, 'yyyy-MM-ddTHH:mm:ss.000000Z') as last_marketing_qualified_at,
        account_user_last_marketing_qualified_reason as last_marketing_qualified_reason,
        right(account_user_event_history, 2000) as last_marketing_qualified_reason_details,
        current_timestamp as updated_at
    from contacts
    -- If a contact is connected to multiple leads with different MQL reason, only export the last reason
    qualify row_number() over (partition by contact_id order by account_user_last_marketing_qualified_at desc) = 1
)

select
    contact_id,
    last_marketing_qualified_at,
    last_marketing_qualified_reason,
    replace(last_marketing_qualified_reason_details, '"', '\'') as last_marketing_qualified_reason_details,
    updated_at
from final
