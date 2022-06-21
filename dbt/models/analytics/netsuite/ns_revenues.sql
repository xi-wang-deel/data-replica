{{ config(
    materialized = "incremental",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "netsuite",
    tags = ["netsuite", "hourly"],
    unique_key = "journal_entry_key",
    on_schema_change = "sync_all_columns",
) }}

-- NS Revenue for Looker

select
    ci.journal_entry_key,
    ci.je_event_type,
    ci.entity_id,
    ci.journal_entry_id,
    ci.transaction_memo,
    ci.account_name,
    ci.account_number,
    ci.deel_platform_legal_entity_id,
    ci.transaction_date,
    ci.currency_name,
    ci.transaction_amount,
    ci.transaction_amount_foreign,
    ci.exchange_rate,
    ci.revenue_stream_id,
    ci.updated_at

from
    {{ ref('ns_transactions') }} ci

where
    ci.account_type_name = 'Income'
    and ci.revenue_stream_id is not null -- not sure is necessary
    and ci.deleted_at is null

{% if is_incremental() %}
    and (ci.updated_at > (select max(updated_at) from {{ this }})
    )
    {% endif %}


