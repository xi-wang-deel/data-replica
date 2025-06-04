-- netsuite_reconciliation_events_overview.sql

{{ config(
    materialized = 'incremental',
    unique_key = 'unique_key',
    transient = false,
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['daily'],
    on_schema_change = 'append_new_columns'
) }}

with date_spine as (
    select date
    from {{ ref('dim_date') }}
    where date <= current_date()
),

{% set events = [
    {'table': 'int_netsuite_reconciliation_account_receivable', 'date_col': 'issued_at', 'amount_col': 'platform_amount_usd', 'event': 'accounts_receivable'},
    {'table': 'int_netsuite_reconciliation_contractor_balance', 'date_col': 'balance_date', 'amount_col': 'platform_balance_usd', 'event': 'contractor_balances'},
    {'table': 'int_netsuite_reconciliation_contractor_clearing', 'date_col': 'platform_at', 'amount_col': 'platform_amount_usd', 'event': 'contractor_clearing'},
    {'table': 'int_netsuite_reconciliation_contractor_payins', 'date_col': 'paid_date', 'amount_col': 'amount_usd', 'event': 'contractor_payins'},
    {'table': 'int_netsuite_reconciliation_contractor_withdrawal_clearing', 'date_col': 'platform_at', 'amount_col': 'platform_amount_usd', 'event': 'contractor_withdrawal_clearing'},
    {'table': 'int_netsuite_reconciliation_contractor_withdrawals', 'date_col': 'paid_at', 'amount_col': 'amount_usd', 'event': 'contractor_withdrawals'},
    {'table': 'int_netsuite_reconciliation_deposits', 'date_col': 'transacted_date', 'amount_col': 'usd_amount', 'event': 'deposits'},
    {'table': 'int_netsuite_reconciliation_prepaid_billing_liability', 'date_col': 'paid_at', 'amount_col': 'amount_usd', 'event': 'prepaid_billing_liability'},
    {'table': 'int_netsuite_reconciliation_revenue_contractor_withdrawals', 'date_col': 'tms_transaction_created_at', 'amount_col': 'fintech_revenue_usd', 'event': 'revenue_contractor_withdrawals'},
    {'table': 'int_netsuite_reconciliation_revenue_parent_invoices', 'date_col': 'invoice_paid_at', 'amount_col': 'fintech_revenue_usd', 'event': 'revenue_parent_invoices'}
] %}

{% for e in events %}
    {{ e.event }} as (
        select
            {{ e.date_col }}::date as date,
            sum({{ e.amount_col }}) as platform_amount_usd,
            '{{ e.event }}' as accounting_event
        from {{ ref(e.table) }}
        group by 1
    ),
{% endfor %}

unioned as (
    {% for e in events %}
        select * from {{ e.event }}{% if not loop.last %}
            union all {% endif %}
    {% endfor %}
),

final as (
    select
        ds.date,
        u.accounting_event,
        sum(u.platform_amount_usd) over (
            partition by u.accounting_event
            order by ds.date
            rows between unbounded preceding and current row
        ) as platform_amount_usd,
        current_date() as saved_at
    from date_spine as ds
        left join unioned as u on ds.date = u.date
)

select
    {{ dbt_utils.generate_surrogate_key(['date', 'accounting_event', 'platform_amount_usd']) }} as unique_key,
    date,
    saved_at,
    accounting_event,
    platform_amount_usd
from final

{% if is_incremental() %}
    where saved_at > (select max(saved_at) from {{ this }}) --noqa
{% endif %}
