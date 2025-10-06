-- test_reconciliation_contractor_balance_incremental.sql

{{ config(
    materialized = 'incremental',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    transient = false,
    incremental_strategy = 'insert_overwrite',
    partition_by = {'field': 'valid_from', 'data_type': 'timestamp'},
    schema = 'fintech',
    unique_key = 'surrogate_key',
    tags = ['daily'],
    enabled = false,
    post_hook=[
        '
        update {{ this }}
        set
            is_current = false,
            valid_to = current_timestamp
        where surrogate_key in (
            select surrogate_key
            from {{ this }}
            where is_current = true
            group by surrogate_key
            having count(*) > 1
        )
        and is_current = true
        and valid_to is null
        '
    ]
) }}

with source_data as (
    select
        unique_key,
        profile_id,
        source,
        platform_balance_usd,
        ns_balance_usd,
        diff_usd,
        abs_diff_usd,
        platform_daily_transaction_amount_usd,
        ns_daily_transaction_amount_usd,
        is_amount_consistent,
        is_month_last_day_or_now,
        balance_date,
        {{ dbt_utils.generate_surrogate_key(['unique_key', 'profile_id', 'source', 'platform_balance_usd', 'ns_balance_usd',
         'diff_usd', 'abs_diff_usd', 'platform_daily_transaction_amount_usd', 'ns_daily_transaction_amount_usd', 'is_amount_consistent',
          'is_month_last_day_or_now', 'balance_date']) }} as hash_val
    from {{ ref('int_netsuite_reconciliation_contractor_balance') }}
),

{% if is_incremental() %}
    latest_target as (
        select
            unique_key,
            hash_val
        from {{ this }}
        where is_current = true
    ),
{% else %}
    latest_target as (
        select
            null as unique_key,
            null as hash_val
        where false
    ),
{% endif %}

new_changes as (
    select s.*
    from source_data as s
        left join latest_target as t
            on s.unique_key = t.unique_key
    where s.hash_val != t.hash_val or t.hash_val is null
),

final as (
    select
        new_changes.*,
        current_timestamp as valid_from,
        null as valid_to,
        true as is_current
    from new_changes
)

select
    {{ dbt_utils.generate_surrogate_key(['unique_key', 'is_current']) }} as surrogate_key,
    *
from final
