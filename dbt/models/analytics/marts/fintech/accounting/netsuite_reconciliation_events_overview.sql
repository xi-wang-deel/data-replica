-- netsuite_reconciliation_events_overview.sql

{{ config(
    materialized = 'incremental',
    unique_key = 'unique_key',
    transient = false,
    incremental_strategy = 'append',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['daily'],
    on_schema_change = 'sync_all_columns'
) }}

with date_spine as (
    select
        date,
        is_month_last_day_or_now

    from {{ ref('dim_date') }}
    where date <= current_date()
),

{% set events = [
    {
        'table': 'int_netsuite_reconciliation_account_receivable',
        'date_col': 'issued_at',
        'amount_col': 'platform_amount_usd',
        'event': 'accounts_receivable',
        'netsuite_account_number': ['131001']
    },
    {
        'table': 'int_netsuite_reconciliation_contractor_balance',
        'date_col': 'balance_date',
        'amount_col': 'platform_balance_usd',
        'event': 'contractor_balances',
        'netsuite_account_number': ['132001', '132000'],
        'netsuite_filter': ''
    },
    {
        'table': 'int_netsuite_reconciliation_contractor_payins',
        'date_col': 'platform_date',
        'amount_col': 'amount_usd',
        'event': 'contractor_payins',
        'netsuite_account_number': ['132001', '132000'],
        'netsuite_filter': 'usd_amount > 0'
    },
    {
        'table': 'int_netsuite_reconciliation_contractor_withdrawals',
        'date_col': 'platform_date',
        'amount_col': 'amount_usd',
        'event': 'contractor_withdrawals',
        'netsuite_account_number': ['132001', '132000'],
        'netsuite_filter': 'usd_amount < 0'
    },
    {
        'table': 'int_netsuite_reconciliation_contractor_union',
        'date_col': 'platform_date',
        'amount_col': 'amount_usd',
        'event': 'contractor_union',
        'netsuite_account_number': ['132001', '132000']
    },
    {
        'table': 'int_netsuite_reconciliation_contractor_clearing',
        'date_col': 'platform_at',
        'amount_col': 'platform_amount_usd',
        'event': 'contractor_clearing',
        'netsuite_account_number': ['131006'],
        'netsuite_filter': ''
    },
    {
        'table': 'int_netsuite_reconciliation_contractor_withdrawal_clearing',
        'date_col': 'platform_at',
        'amount_col': 'platform_amount_usd',
        'event': 'contractor_withdrawal_clearing',
        'netsuite_account_number': ['260402'],
        'netsuite_filter': ''
    },
    {
        'table': 'int_netsuite_reconciliation_deposits',
        'date_col': 'transacted_date',
        'amount_col': 'usd_amount',
        'event': 'deposits',
        'netsuite_account_number': ['210442', '210221', '210440', '210222'],
        'netsuite_filter': ''
    },
    {
        'table': 'int_netsuite_reconciliation_prepaid_billing_liability',
        'date_col': 'paid_at',
        'amount_col': 'amount_usd',
        'event': 'prepaid_billing_liability',
        'netsuite_account_number': ['210243'],
        'netsuite_filter': ''
    },
    {
        'table': 'int_netsuite_reconciliation_revenue_contractor_withdrawals',
        'date_col': 'tms_transaction_created_at',
        'amount_col': 'fintech_revenue_usd',
        'event': 'revenue_contractor_withdrawals',
        'netsuite_account_number': ['400018', '400009', '400017', '400011'],
        'netsuite_filter': ''
    },
    {
        'table': 'int_netsuite_reconciliation_revenue_parent_invoices',
        'date_col': 'invoice_paid_at',
        'amount_col': 'fintech_revenue_usd',
        'event': 'revenue_parent_invoices',
        'netsuite_account_number': ['400015', '400014', '400013', '400081'],
        'netsuite_filter': ''
    }
] %}

{% for e in events %}
    {{ e.event }}_netsuite as (
        select
            transaction_date::date as date,
            sum(usd_amount) as netsuite_amount_usd
        from {{ ref('int_netsuite_transaction_lines') }}
        where
            reversal_date is null
            and account_number in (
                {% for acct in e.netsuite_account_number %}                    '{{ acct }}'{% if not loop.last %}, {% endif %}

                {% endfor %}
            )
            {% if e.netsuite_filter %}and {{ e.netsuite_filter }} {% endif %}
        group by all
    ),

    {{ e.event }}_platform as (
        select
            {{ e.date_col }}::date as date,
            sum({{ e.amount_col }}) as platform_amount_usd
        from {{ ref(e.table) }}
        group by 1
    ),

    {{ e.event }} as (
        select
            p.date,
            '{{ e.event }}' as accounting_event,
            p.platform_amount_usd,
            ns.netsuite_amount_usd

        from {{ e.event }}_platform as p
            left join {{ e.event }}_netsuite as ns on p.date = ns.date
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
        ds.is_month_last_day_or_now,
        u.accounting_event,
        sum(u.platform_amount_usd) over (
            partition by u.accounting_event
            order by ds.date
            rows between unbounded preceding and current row
        ) as platform_amount_usd,
        sum(u.netsuite_amount_usd) over (
            partition by u.accounting_event
            order by ds.date
            rows between unbounded preceding and current row
        ) as netsuite_amount_usd,
        current_date() as saved_at
    from date_spine as ds
        left join unioned as u on ds.date = u.date
    where u.accounting_event is not null
)

select
    {{ dbt_utils.generate_surrogate_key(['date', 'saved_at', 'accounting_event']) }} as unique_key,
    date,
    saved_at,
    accounting_event,
    platform_amount_usd,
    netsuite_amount_usd
from final

{% if is_incremental() %}
    where saved_at > (select max(saved_at) from {{ this }}) --noqa
{% endif %}
