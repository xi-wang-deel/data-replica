-- int_fx_ns_attributes
{{
    config(
        materialized = 'table',
        schema = 'fintech',
        unique_key = 'unique_key',
        tags = ['hourly']
    )
}}

with base_currency_data as (
    select
        cr.effective_date,
        cr.exchange_rate,
        c1.symbol as source_currency,
        c2.symbol as base_currency,
        cr.transaction_currency_id,
        cr.base_currency_id,
        cr.last_modified_date
    from {{ ref('stg_netsuite_deel__currency_rate') }} as cr
        inner join {{ ref('stg_netsuite_deel__currencies') }} as c1
            on cr.transaction_currency_id = c1.currency_id
        inner join {{ ref('stg_netsuite_deel__currencies') }} as c2
            on cr.base_currency_id = c2.currency_id
    qualify
        row_number() over (
            partition by cr.base_currency_id, cr.transaction_currency_id, cr.effective_date
            order by cr.last_modified_date desc
        ) = 1 -- pick latest rate for each day
),

currency_pl_fx as (
    -- Monthly average for P&L
    select
        base_currency,
        source_currency,
        to_char(effective_date, 'yyyy-mm') as period,
        'monthly' as granularity,
        avg(exchange_rate) as avg_exchange_rate,
        'pl' as type
    from base_currency_data
    group by all

    union all

    -- Yearly average for P&L
    select
        base_currency,
        source_currency,
        to_char(effective_date, 'yyyy') as period,
        'yearly' as granularity,
        avg(exchange_rate) as avg_exchange_rate,
        'pl' as type
    from base_currency_data
    group by all
),

currency_bs_fx as (
    -- Latest monthly rate for BS
    select
        base_currency,
        source_currency,
        to_char(effective_date, 'yyyy-mm') as period,
        'monthly' as granularity,
        exchange_rate as avg_exchange_rate,
        'bs' as type

    from base_currency_data
    qualify
        row_number() over (
            partition by base_currency_id, transaction_currency_id, to_char(effective_date, 'yyyy-mm')
            order by
                case when extract(month from effective_date) = 12 then 1 else 2 end,
                effective_date desc
        ) = 1 -- pick latest monthly rate

    union all

    -- Latest yearly rate for BS
    select
        base_currency,
        source_currency,
        to_char(effective_date, 'yyyy') as period,
        'yearly' as granularity,
        exchange_rate as avg_exchange_rate,
        'bs' as type
    from base_currency_data
    qualify row_number() over (
        partition by base_currency_id, transaction_currency_id, to_char(effective_date, 'yyyy')
        order by
            case when extract(month from effective_date) = 12 then 1 else 2 end,
            effective_date desc
    ) = 1 -- pick latest yearly rate
),

final as (
    select * from currency_pl_fx
    union all
    select * from currency_bs_fx
)

select
    {{ dbt_utils.generate_surrogate_key(['base_currency', 'source_currency', 'period', 'granularity', 'avg_exchange_rate', 'type']) }} as unique_key,
    *
from final
