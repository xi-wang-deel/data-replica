-- outbound_salesforce_lead.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'lead_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    on_schema_change = 'sync_all_columns',
    tags = ['salesforce']
) }}


with salesforce_leads as (
    select
        *,
        sales_ready_at::timestamp_ntz(0) as sales_ready_at_ntz,
        {{ dbt_utils.generate_surrogate_key(['sales_ready_at_ntz', 'mql_reason', 'mql_reason_details']) }} as last_mql_reason_key
    from {{ ref('stg_salesforce_deel__leads') }}
),


modified as (
    select
        lead_id,
        account_user_last_marketing_qualified_at::timestamp_ntz(0) as account_user_last_marketing_qualified_at_ntz,
        to_varchar(account_user_last_marketing_qualified_at, 'yyyy-MM-ddTHH:mi:ss.000000Z') as last_marketing_qualified_at,
        account_user_last_marketing_qualified_reason as last_marketing_qualified_reason,
        right(replace(account_user_event_history, '"', '\''), 2000) as last_marketing_qualified_reason_details,
        {{ dbt_utils.generate_surrogate_key(['account_user_last_marketing_qualified_at_ntz', 'account_user_last_marketing_qualified_reason',
            'last_marketing_qualified_reason_details']) }} as last_mql_reason_key
    from {{ ref('int_client_intelligence_account_users') }}
),

final as (
    select
        m.*,
        current_timestamp as updated_at
    from
        modified as m
    {% if is_incremental() %} --noqa
            left join salesforce_leads as sc
                on m.lead_id = sc.lead_id
    {% endif %} --noqa
    where
        m.lead_id is not null
        and m.last_marketing_qualified_at is not null
    {% if is_incremental() %} --noqa
            and m.last_mql_reason_key != sc.last_mql_reason_key
    {% endif %} --noqa
)

select * from final
