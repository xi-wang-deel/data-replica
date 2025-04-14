-- outbound_salesforce_contact.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'contact_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    on_schema_change = 'sync_all_columns',
    tags = ['salesforce']
) }}

with salesforce_contacts as (
    select
        *,
        sales_ready_at::timestamp_ntz(0) as sales_ready_at_ntz,
        {{ dbt_utils.generate_surrogate_key(['sales_ready_at_ntz', 'mql_reason', 'mql_reason_details']) }} as last_mql_reason_key
    from {{ ref('stg_salesforce_deel__contacts') }}
),

modified as (
    select
        contact_id,
        account_user_last_marketing_qualified_at::timestamp_ntz(0) as account_user_last_marketing_qualified_at_ntz,
        to_varchar(account_user_last_marketing_qualified_at, 'yyyy-MM-ddTHH:mi:ss.000000Z') as last_marketing_qualified_at,
        account_user_last_marketing_qualified_reason as last_marketing_qualified_reason,
        right(replace(account_user_event_history, '"', '\''), 2000) as last_marketing_qualified_reason_details,
        {{ dbt_utils.generate_surrogate_key(['account_user_last_marketing_qualified_at_ntz', 'account_user_last_marketing_qualified_reason',
            'last_marketing_qualified_reason_details']) }} as last_mql_reason_key
    from {{ ref('int_client_intelligence_account_users') }}
    -- If a contact is connected to multiple leads with different MQL reason, only export the last reason
    qualify row_number() over (partition by contact_id order by account_user_last_marketing_qualified_at desc) = 1
),

final as (
    select
        m.*,
        current_timestamp as updated_at
    from
        modified as m
    {% if is_incremental() %} --noqa
            left join salesforce_contacts as sc
                on m.contact_id = sc.contact_id
    {% endif %} --noqa
    where
        m.contact_id is not null
        and m.last_marketing_qualified_at is not null
    {% if is_incremental() %} --noqa
            and m.last_mql_reason_key != sc.last_mql_reason_key
    {% endif %} --noqa
)

select * from final
