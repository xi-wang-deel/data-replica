-- int_client_balances_daily

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with base_balances as ( -- table of transactions & organization balances from 2019-01-01
    select
        organization_id,
        currency,
        general_funds_local_currency as general_funds_lc,
        general_funds_usd,
        eor_early_invoicing_funds_local_currency as eor_early_invoicing_funds_lc,
        eor_early_invoicing_funds_usd,
        null as prepaid_billing_credits_balance_usd,
        null as deel_granted_credits_balance_usd,
        created_at,
        date_trunc('day', created_at) as created_date
    from {{ ref('int_client_balance_transactions_reconciliation') }}
),

credits_balances as ( -- table of transactions related to organization credits balances from 2019-01-01
    select
        organization_id,
        'USD' as currency,
        null as general_funds_lc,
        null as general_funds_usd,
        null as eor_early_invoicing_funds_lc,
        null as eor_early_invoicing_funds_usd,
        prepaid_billing_credits_balance_usd,
        deel_granted_credits_balance_usd,
        created_at,
        date_trunc('day', created_at) as created_date
    from {{ ref('int_fee_balance_transactions') }}
),

balances_unioned as (
    select * from base_balances
        union all
    select * from credits_balances
),

balances_fix as (
    select
        organization_id,
        created_at,
        created_date,
        currency,
        coalesce(general_funds_lc, lag(general_funds_lc) ignore nulls
            over (partition by organization_id, currency order by created_at), 0) as general_funds_lc,
        coalesce(general_funds_usd, lag(general_funds_usd) ignore nulls
            over (partition by organization_id, currency order by created_at), 0) as general_funds_usd,
        coalesce(eor_early_invoicing_funds_lc, lag(eor_early_invoicing_funds_lc) ignore nulls
            over (partition by organization_id, currency order by created_at), 0) as eor_early_invoicing_funds_lc,
        coalesce(eor_early_invoicing_funds_usd, lag(eor_early_invoicing_funds_usd) ignore nulls
            over (partition by organization_id, currency order by created_at), 0) as eor_early_invoicing_funds_usd,
        coalesce(prepaid_billing_credits_balance_usd, lag(prepaid_billing_credits_balance_usd) ignore nulls
            over (partition by organization_id, currency order by created_at), 0) as prepaid_billing_credits_balance_usd,
        coalesce(deel_granted_credits_balance_usd, lag(deel_granted_credits_balance_usd) ignore nulls
            over (partition by organization_id, currency order by created_at), 0) as deel_granted_credits_balance_usd,
        row_number()
            over (
                partition by organization_id, currency, created_at::date
                order by created_at desc
            )
        = 1 as is_eod_balance
    from balances_unioned
),

base_balances_min_max as ( -- organization balance date range. it will be used to filter the dates the organization had a balance <> 0
    select
        organization_id,
        currency,
        min(created_date) as min_date,
        max(created_date) as max_date
    from balances_fix
    group by all
),

balances as ( -- filter only eod balances for each organization
    select
        mm.organization_id,
        mm.currency,
        mm.min_date as min_date,
        iff(ifnull(bf.general_funds_usd, 0) = 0 and ifnull(bf.eor_early_invoicing_funds_usd, 0) = 0 and ifnull(bf.prepaid_billing_credits_balance_usd, 0) = 0 and ifnull(bf.deel_granted_credits_balance_usd, 0) = 0, mm.max_date, current_date()) as max_date

    from base_balances_min_max as mm
        left join balances_fix as bf
            on
                mm.organization_id = bf.organization_id
                and mm.currency = bf.currency
                and mm.max_date = bf.created_date
                and bf.is_eod_balance = true
),

base_dates_balances as ( -- join all dates from dim_dates with client balances
    select
        dim_date.date,
        balances.currency,
        balances.organization_id
    from {{ ref('int_date') }} as dim_date
        left join balances
            on
                dim_date.date >= balances.min_date
                and dim_date.date <= balances.max_date
    where dim_date.date >= '2023-01-01' and dim_date.date < current_date()
),

balances_final as (
    select
        bdb.date as balance_date,
        bdb.organization_id,
        bdb.currency,
        coalesce(general_funds_lc, lag(general_funds_lc) ignore nulls
            over (partition by bdb.organization_id, bdb.currency order by bdb.date), 0) as general_funds_lc,
        coalesce(general_funds_usd, lag(general_funds_usd) ignore nulls
            over (partition by bdb.organization_id, bdb.currency order by bdb.date), 0) as general_funds_usd,
        coalesce(eor_early_invoicing_funds_lc, lag(eor_early_invoicing_funds_lc) ignore nulls
            over (partition by bdb.organization_id, bdb.currency order by bdb.date), 0) as eor_early_invoicing_funds_lc,
        coalesce(eor_early_invoicing_funds_usd, lag(eor_early_invoicing_funds_usd) ignore nulls
            over (partition by bdb.organization_id, bdb.currency order by bdb.date), 0) as eor_early_invoicing_funds_usd,
        coalesce(prepaid_billing_credits_balance_usd, lag(prepaid_billing_credits_balance_usd) ignore nulls
            over (partition by bdb.organization_id, bdb.currency order by bdb.date), 0) as prepaid_billing_credits_balance_usd,
        coalesce(deel_granted_credits_balance_usd, lag(deel_granted_credits_balance_usd) ignore nulls
            over (partition by bdb.organization_id, bdb.currency order by bdb.date), 0) as deel_granted_credits_balance_usd
    from base_dates_balances bdb
        left join balances_fix bf
            on
                bdb.organization_id = bf.organization_id
                and bdb.currency = bf.currency
                and bdb.date = bf.created_date
                and bf.is_eod_balance = true
    where bdb.organization_id is not null
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'balance_date', 'currency']) }} as client_balances_daily_id,

        -- Strings
        organization_id,
        currency,

        -- Numerics
        general_funds_usd,
        general_funds_lc,
        eor_early_invoicing_funds_usd,
        eor_early_invoicing_funds_lc,
        prepaid_billing_credits_balance_usd,
        deel_granted_credits_balance_usd,

        -- Booleans
        last_day(balance_date) = balance_date as is_last_day_month,
        (general_funds_usd < 0 or eor_early_invoicing_funds_usd < 0 or prepaid_billing_credits_balance_usd < 0 or deel_granted_credits_balance_usd < 0) as has_negative_balance,

        -- Dates
        balance_date,

        -- Timestamps
        sysdate() as loaded_at

    from balances_final
)

select * from final
