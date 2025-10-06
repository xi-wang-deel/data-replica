-- int_netsuite_by_invoice_account_receivable

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'invoice_id',
    tags = ['hourly']
  )
}}

{% set list_months = generate_month_list_from_date() %} -- Returns list of dates formatted as - line[1]: 2024_01_01, line[2]: 2024-01-01

with group_by_invoice as (
    select
        coalesce(adjusted_invoice_id, '-1') as invoice_id,
        invoice_type,
        array_to_string(array_slice(array_agg(distinct journal_entry_id), 0, 5), ',') as netsuite_array_journal_entry_id,
        {% for line in list_months %}
            boolor_agg(posting_date < '{{ line[2] }}' and (reversal_date is null or reversal_date >= '{{ line[2] }}'))
                as has_netsuite_transaction_before_{{ line[1] }},
            sum(coalesce(iff(posting_date < '{{ line[2] }}' and (reversal_date is null or reversal_date >= '{{ line[2] }}'), usd_amount, null), 0))
                as netsuite_amount_{{ line[1] }}_usd,
            sum(coalesce(iff(posting_date < '{{ line[2] }}' and (reversal_date is null or reversal_date >= '{{ line[2] }}'), lc_amount, null), 0))
                as netsuite_amount_{{ line[1] }}_lc {%- if loop.index != list_months|length -%} , {% endif %}
        {% endfor %}

    from {{ ref('int_netsuite_invoice_mapping') }}
    group by all
),

final as (
    select
        -- IDs
        invoice_id as netsuite_invoice_id,

        -- Strings
        invoice_type as netsuite_invoice_type,
        netsuite_array_journal_entry_id,

        -- Numerics
        has_netsuite_transaction_before_2023_01_01,
        netsuite_amount_2023_01_01_usd,
        netsuite_amount_2023_01_01_lc,
        has_netsuite_transaction_before_2023_02_01,
        netsuite_amount_2023_02_01_usd,
        netsuite_amount_2023_02_01_lc,
        has_netsuite_transaction_before_2023_03_01,
        netsuite_amount_2023_03_01_usd,
        netsuite_amount_2023_03_01_lc,
        has_netsuite_transaction_before_2023_04_01,
        netsuite_amount_2023_04_01_usd,
        netsuite_amount_2023_04_01_lc,
        has_netsuite_transaction_before_2023_05_01,
        netsuite_amount_2023_05_01_usd,
        netsuite_amount_2023_05_01_lc,
        has_netsuite_transaction_before_2023_06_01,
        netsuite_amount_2023_06_01_usd,
        netsuite_amount_2023_06_01_lc,
        has_netsuite_transaction_before_2023_07_01,
        netsuite_amount_2023_07_01_usd,
        netsuite_amount_2023_07_01_lc,
        has_netsuite_transaction_before_2023_08_01,
        netsuite_amount_2023_08_01_usd,
        netsuite_amount_2023_08_01_lc,
        has_netsuite_transaction_before_2023_09_01,
        netsuite_amount_2023_09_01_usd,
        netsuite_amount_2023_09_01_lc,
        has_netsuite_transaction_before_2023_10_01,
        netsuite_amount_2023_10_01_usd,
        netsuite_amount_2023_10_01_lc,
        has_netsuite_transaction_before_2023_11_01,
        netsuite_amount_2023_11_01_usd,
        netsuite_amount_2023_11_01_lc,
        has_netsuite_transaction_before_2023_12_01,
        netsuite_amount_2023_12_01_usd,
        netsuite_amount_2023_12_01_lc,
        has_netsuite_transaction_before_2024_01_01,
        netsuite_amount_2024_01_01_usd,
        netsuite_amount_2024_01_01_lc,
        has_netsuite_transaction_before_2024_02_01,
        netsuite_amount_2024_02_01_usd,
        netsuite_amount_2024_02_01_lc,
        has_netsuite_transaction_before_2024_03_01,
        netsuite_amount_2024_03_01_usd,
        netsuite_amount_2024_03_01_lc,
        has_netsuite_transaction_before_2024_04_01,
        netsuite_amount_2024_04_01_usd,
        netsuite_amount_2024_04_01_lc,
        has_netsuite_transaction_before_2024_05_01,
        netsuite_amount_2024_05_01_usd,
        netsuite_amount_2024_05_01_lc,
        has_netsuite_transaction_before_2024_06_01,
        netsuite_amount_2024_06_01_usd,
        netsuite_amount_2024_06_01_lc,
        has_netsuite_transaction_before_2024_07_01,
        netsuite_amount_2024_07_01_usd,
        netsuite_amount_2024_07_01_lc,
        has_netsuite_transaction_before_2024_08_01,
        netsuite_amount_2024_08_01_usd,
        netsuite_amount_2024_08_01_lc,
        has_netsuite_transaction_before_2024_09_01,
        netsuite_amount_2024_09_01_usd,
        netsuite_amount_2024_09_01_lc,
        has_netsuite_transaction_before_2024_10_01,
        netsuite_amount_2024_10_01_usd,
        netsuite_amount_2024_10_01_lc,
        has_netsuite_transaction_before_2024_11_01,
        netsuite_amount_2024_11_01_usd,
        netsuite_amount_2024_11_01_lc,
        has_netsuite_transaction_before_2024_12_01,
        netsuite_amount_2024_12_01_usd,
        netsuite_amount_2024_12_01_lc,
        has_netsuite_transaction_before_2025_01_01,
        netsuite_amount_2025_01_01_usd,
        netsuite_amount_2025_01_01_lc,
        has_netsuite_transaction_before_2025_02_01,
        netsuite_amount_2025_02_01_usd,
        netsuite_amount_2025_02_01_lc,
        has_netsuite_transaction_before_2025_03_01,
        netsuite_amount_2025_03_01_usd,
        netsuite_amount_2025_03_01_lc,
        has_netsuite_transaction_before_2025_04_01,
        netsuite_amount_2025_04_01_usd,
        netsuite_amount_2025_04_01_lc,
        has_netsuite_transaction_before_2025_05_01,
        netsuite_amount_2025_05_01_usd,
        netsuite_amount_2025_05_01_lc,
        has_netsuite_transaction_before_2025_06_01,
        netsuite_amount_2025_06_01_usd,
        netsuite_amount_2025_06_01_lc,
        has_netsuite_transaction_before_2025_07_01,
        netsuite_amount_2025_07_01_usd,
        netsuite_amount_2025_07_01_lc,
        has_netsuite_transaction_before_2025_08_01,
        netsuite_amount_2025_08_01_usd,
        netsuite_amount_2025_08_01_lc,
        has_netsuite_transaction_before_2025_09_01,
        netsuite_amount_2025_09_01_usd,
        netsuite_amount_2025_09_01_lc,
        has_netsuite_transaction_before_2025_10_01,
        netsuite_amount_2025_10_01_usd,
        netsuite_amount_2025_10_01_lc

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

    from group_by_invoice
)

select *
from final
