-- int_netsuite_fx_reevaluation

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with ns_currency_rate as (
    select
        transaction_currency_id,
        effective_date,
        base_currency_id,
        exchange_rate,
        row_number() over (
            /*stg might have many record for the same `currency | date`, the model will prioritize the DIRECT rate*/
            partition by transaction_currency_id, effective_date, base_currency_id
            order by
                case
                    when fx_source_method = 'DIRECT' then 1
                    when fx_source_method = 'MANUAL' then 2
                    else 3
                end,
                last_modified_date desc
        ) as rn
    from {{ ref('stg_netsuite_deel__currency_rate') }}
    qualify
        rn = 1
),

int_forex as (
    select
        conversion_date,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
    where
        from_currency = 'USD' /* Currently, all rates are in USD. This condition is included in case it changes in the future */
),

stg_netsuite_deel__currency_rate as (
    select *
    from {{ ref('stg_netsuite_deel__currency_rate') }}
    qualify row_number() over (partition by base_currency_id, transaction_currency_id, effective_date order by last_modified_date desc) = 1
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['t.transaction_id', 'tal.transaction_line_id']) }} as unique_key,
        t.transaction_id,
        tal.transaction_line_id,
        t.journal_entry_id,
        nsacc.parent_account_number,
        t.reversal_transaction_id,

        -- Strings
        nsacc.account_description,
        nsacc.account_name,
        nsacc.account_type,
        nsacc.account_number as account_number,
        nsacc.subsidiary_name as account_subsidiary_name,
        nsacc.subsidiary_full_name as account_subsidiary_full_name,
        sub.subsidiary_name as transaction_subsidiary_name,
        sub.subsidiary_full_name as transaction_subsidiary_full_name,
        crr.symbol as transaction_currency,
        crr2.symbol as subsidiary_currency,
        tl.memo as transaction_line_memo,
        nsacc.account_category,
        -- Numerics
        crt.exchange_rate,
        case
            when t.currency_id = 1 then tal.amount * -1 /*currency_id = 1 = usd*/
            when crt.exchange_rate is not null then tal.amount * crt.exchange_rate * -1
            else tal.amount * -1 / fx.fx_rate /* in case the crt.exchange_rate is null, use fintech fx as backup*/
        end as usd_amount,
        tl.net_amount * -1 as lc_amount,
        case
            when round(lc_amount, 2) = round(usd_amount, 2) and subsidiary_currency is not null then round((usd_amount * crt.exchange_rate), 2)
            else lc_amount
        end as subsidiary_currency_amount,

        -- Dates
        t.transaction_date,
        t.reversal_date,
        ap.posting_date,
        t._fivetran_synced

    from {{ ref('stg_netsuite_deel__transactions') }} as t
        left join {{ ref('stg_netsuite_deel__transaction_lines') }} as tl
            on t.transaction_id = tl.transaction_id
        left join {{ ref('stg_netsuite_deel__accounting_period') }} as ap
            on t.posting_period_id = ap.posting_period_id
        left join {{ ref('int_netsuite_accounts') }} as nsacc
            on tl.account_id = nsacc.account_id
        left join {{ ref('stg_netsuite_deel__previous_transaction_accountingline_link') }} as ptal
            on
                t.transaction_id = ptal.next_doc
                and t.transaction_id = ptal.next_line_id
        left join {{ ref('stg_netsuite_deel__subsidiary') }} as sub
            on tl.subsidiary_id = sub.subsidiary_id

        /* fx amount + FX to usd */
        left join {{ ref('stg_netsuite_deel__transaction_accountingline') }} as tal
            on
                tl.transaction_id = tal.transaction_id
                and tl.transaction_line_id = tal.transaction_line_id
        left join ns_currency_rate as crt
            on
                t.currency_id = crt.transaction_currency_id
                and ap.posting_date::date = crt.effective_date
                and sub.subsidiary_currency_id = crt.base_currency_id
        left join {{ ref('stg_netsuite_deel__currencies') }} as crr
            on t.currency_id = crr.currency_id
        left join int_forex as fx
            on
                crr.symbol = fx.to_currency
                and date_trunc(day, fx.conversion_date) = date_trunc(day, ap.posting_date)
        left join {{ ref('stg_netsuite_deel__accounting_book_subsidiaries') }} as abs
            on sub.subsidiary_id = abs.subsidiary_id and abs.accounting_book = 2
        left join {{ ref('stg_netsuite_deel__currencies') }} as crr2
            on abs.currency_id = crr2.currency_id
        left join stg_netsuite_deel__currency_rate as crt2
            on
                abs.currency_id = crt2.base_currency_id
                and sub.subsidiary_currency_id = crt2.transaction_currency_id
                and ap.posting_date = crt2.effective_date
    where
        t.type = 'FxReval'
        and tal.transaction_line_id > 0
)

select *
from final
