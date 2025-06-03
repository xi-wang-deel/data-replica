-- reconciliation_revenue

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['daily']
) }}


with final as (
    select
        ns_account_number,
        source,
        invoice_id,

        -- Lists
        list_revenue_keys,
        list_ns_transaction_ids,
        list_ns_transaction_line_unique_keys,
        list_ns_journal_entry_ids,

        -- Fact Revenues
        fr_revenue_date,
        fr_lc_amount,
        fr_usd_amount,
        fr_currency,
        fr_fx_rate,

        -- NetSuite Data
        ns_revenue_date,
        ns_lc_amount,
        ns_usd_amount,
        ns_currency,
        ns_fx_rate,

        revenue_stream_name,
        primary_key,
        usd_amount_estimate,

        -- Match Flags
        is_revenue_date_match,
        is_revenue_year_month_match,
        is_usd_amount_match,
        is_lc_amount_match,
        is_usd_amount_approximate_match,
        is_lc_amount_approximate_match,
        is_currency_match,
        is_fx_rate_match,

        -- Match Details
        match_case_description,
        match_case

    from {{ ref('int_netsuite_reconciliation_revenue') }}
)

select *
from final
