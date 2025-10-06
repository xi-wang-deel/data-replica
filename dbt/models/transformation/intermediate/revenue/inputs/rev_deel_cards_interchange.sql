-- rev_deel_cards_interchange.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}


with org_map as (
    select
        date,
        contractor_profile_id,
        contract_id,
        organization_id,
        count(*) over (partition by contractor_profile_id, date) as org_count
    from {{ ref('temp_contract_profile_org_mapping') }}
    group by 1, 2, 3, 4
),

refunds as (
    select
        card_id,
        original_authorization_code,
        transaction_currency,
        sum(transaction_amount) as transaction_amount,
        sum(account_amount) as transaction_amount_usd
    from
        {{ ref('int_deel_card_transactions') }}
    where
        type = 'refund'
        and status = 'approved'
        and card_id is not null
    group by all
),

transactions as (
    select
        t.card_transaction_id,
        t.worker_id as profile_id,
        t.created_at::date as created_date,
        t.created_at,
        t.card_issuer,
        t.card_id,
        --subtracting refunds from the transactions and aligning then under the same currency
        case
            when r.original_authorization_code is not null and r.transaction_currency = t.transaction_currency
                then t.transaction_amount - r.transaction_amount
            when r.original_authorization_code is not null and r.transaction_currency != t.transaction_currency
                then t.account_amount - r.transaction_amount_usd
            when r.original_authorization_code is null then t.account_amount
        end as transaction_amount,
        --aligning in a single currency
        case
            when
                r.original_authorization_code is not null and r.transaction_currency = t.transaction_currency
                then t.transaction_currency
            else t.account_currency  -- account_currency is always USD
        end as transaction_currency
    from
        {{ ref('int_deel_card_transactions') }} as t
        inner join {{ ref('int_deel_card_cards') }} as c
            on t.card_id = c.card_id
        left join refunds as r
            on
                t.auth_code = r.original_authorization_code
                and t.card_id = r.card_id
    where
        t.type in ('settlement_direct_debit', 'pos_tx')
        and t.status = 'approved'
),

transactions_org_attribution as (
    select
        t.card_transaction_id,
        t.profile_id,
        t.created_date,
        t.created_at,
        t.card_id,
        t.card_issuer,
        om.contract_id,
        om.organization_id,
        div0null(t.transaction_amount, coalesce(om.org_count, 1)) as transaction_amount_lc,
        fx.fx_rate as fx_rate,
        iff(
            t.card_transaction_id is not null and t.transaction_currency != 'USD' and transaction_amount_lc > 0,
            transaction_amount_lc / fx.fx_rate, transaction_amount_lc
        ) as transaction_amount_usd,
        t.transaction_currency
    from
        transactions as t
        left join {{ ref('int_forex') }} as fx
            on
                t.created_date = fx.conversion_date
                and t.transaction_currency = fx.to_currency
        left join org_map as om
            on
                t.created_date = om.date::date
                and t.profile_id = om.contractor_profile_id
    where
        t.transaction_amount != 0
        and t.transaction_amount is not null
),

transactions_revenue_rates as (
    select
        toa.card_transaction_id as transaction_id,
        toa.profile_id,
        toa.created_date,
        toa.created_at,
        toa.card_issuer,
        toa.transaction_currency as currency,
        toa.contract_id,
        toa.organization_id,
        toa.fx_rate,
        --if the transaction amount is smaller than the minimum, use the primary multiplier
        --if not, use the secondary multiplier. if that transaction doesn't have a secundary, keep the primary rate
        --rates defined between Deel and the card issuer company provided by Business Controls
        case
            when toa.transaction_amount_usd < coalesce(rc.minimum_transaction_amount, 0) then rc.primary_multiplier_rate
            else coalesce(rc.secundary_multiplier_rate, rc.primary_multiplier_rate)
        end as revenue_multiplier_rate,
        toa.transaction_amount_usd * revenue_multiplier_rate as total_interchange_usd,
        toa.transaction_amount_lc * revenue_multiplier_rate as total_interchange_lc

    from
        transactions_org_attribution as toa
        left join {{ ref('revenue_cards_rates') }} as rc
            on
                toa.created_date between rc.start_date and coalesce(rc.end_date, '2100-01-01')
                and toa.card_issuer = rc.card_issuer
                and rc.revenue_stream = 'card_interchange'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['transaction_id', 'contract_id', 'total_interchange_usd']) }} as unique_key,
        null as line_item_id,
        transaction_id,
        profile_id,
        null as invoice_id,
        contract_id,
        organization_id,
        3 as revenue_stream_id,

        -- Strings
        currency,
        null as line_item_type,
        null as invoice_status,
        null as payment_method,

        -- Numbers
        fx_rate,
        total_interchange_lc as amount_in_local_currency,
        total_interchange_usd as revenue_in_usd,

        -- Timestamps
        created_date as revenue_date,
        created_at as revenue_date_ts,
        created_date as sales_revenue_date
    from transactions_revenue_rates
)

select * from final
