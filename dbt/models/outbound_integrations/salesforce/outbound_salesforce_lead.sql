-- outbound_salesforce_lead.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'lead_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    tags = ['daily']
) }}

with leads as (
    select *
    from {{ ref('int_account_users_enriched') }}
    where
        lead_id is not null
        and account_user_last_marketing_qualified_at is not null
    {% if is_incremental() %} --noqa
        and account_user_last_marketing_qualified_at >= (select max(updated_at::date) from {{ this }}) --noqa
    {% endif %} --noqa
),

final as (
    select
        lead_id,
        to_varchar(account_user_last_marketing_qualified_at, 'yyyy-MM-ddTHH:mm:ss.000000Z') as last_marketing_qualified_at,
        account_user_last_marketing_qualified_reason as last_marketing_qualified_reason,
        right(account_user_event_history, 2000) as last_marketing_qualified_reason_details,
        current_timestamp as updated_at
    from leads
)

select
    lead_id,
    last_marketing_qualified_at,
    last_marketing_qualified_reason,
    replace(last_marketing_qualified_reason_details, '"', '\'') as last_marketing_qualified_reason_details,
    updated_at
from final
