-- rev_fx_deel_card.sql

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

transactions as (
    select
        t.card_transaction_id as transaction_id,
        t.created_at::date as created_date,
        t.created_at,
        t.worker_id as profile_id,
        t.transaction_currency as currency,
        t.card_issuer,
        case
            when t.type in ('deposit', 'withdrawal') then 'card_load_fx'
            when t.type = 'pos_tx' then 'card_spend_fx'
        end as revenue_type,
        --transaction amount is the transaction in local currency. Here we are applying the logic of this load
        --which consists in the transaction amount multiplied by one rate and divided by the other. Defined by business controls with the issuer company
        case
            when revenue_type = 'card_load_fx' then (t.transaction_amount * rc.primary_multiplier_rate) / rc.divider_rate
            when revenue_type = 'card_spend_fx' then (t.transaction_amount * rc.primary_multiplier_rate)
        end as transaction_local_currency,
        --same logic applies here but the converted amount lives in the account amount field. So account_amount = transaction_amount in USD
        case
            when revenue_type = 'card_load_fx' then (t.account_amount * rc.primary_multiplier_rate) / rc.divider_rate
            when revenue_type = 'card_spend_fx' then (t.account_amount * rc.primary_multiplier_rate)
        end as transaction_usd
    from {{ ref('int_deel_card_transactions') }} as t
        left join {{ ref('revenue_cards_rates') }} as rc
            on
                created_date between rc.start_date and coalesce(rc.end_date, '2100-01-01')
                and t.card_issuer = rc.card_issuer
                and revenue_type = rc.revenue_stream
    where
        t.transaction_currency != 'USD'
        and t.status = 'approved'
),

contract_org_attribution as (
    select
        t.transaction_id,
        t.created_date,
        t.created_at,
        t.profile_id,
        om.contract_id,
        om.organization_id,
        t.currency,
        t.card_issuer,
        t.revenue_type,
        div0null(t.transaction_local_currency, coalesce(om.org_count, 1)) as amount_in_local_currency,
        div0null(t.transaction_usd, coalesce(om.org_count, 1)) as revenue_in_usd

    from transactions as t

        left join org_map as om
            on
                t.created_date = om.date::date
                and t.profile_id = om.contractor_profile_id
),

final as (
    select
        null as line_item_id,
        transaction_id,
        profile_id,
        null as invoice_id,
        contract_id,
        organization_id,
        case
            when revenue_type = 'card_load_fx' then 13
            when revenue_type = 'card_spend_fx' then 14
        end as revenue_stream_id,

        -- Strings
        currency,
        null as line_item_type,
        null as invoice_status,
        null as payment_method,

        -- Numbers
        div0null(amount_in_local_currency, revenue_in_usd) as fx_rate,
        amount_in_local_currency,
        revenue_in_usd,

        -- Timestamps
        created_date as revenue_date,
        created_at as revenue_date_ts,
        created_date as sales_revenue_date
    from contract_org_attribution
    where revenue_in_usd > 0
)

select
    {{ dbt_utils.generate_surrogate_key(['transaction_id', 'contract_id', 'revenue_stream_id']) }} as unique_key,
    *
from final
