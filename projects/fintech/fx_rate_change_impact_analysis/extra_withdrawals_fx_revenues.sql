-- Estimate the extra revenues of changing the FX rate from mid to bid/ask
with load_fx_rate as (
    select
        *
    from raw.deel_fx_rate_mesh.exchange_rate_time_series
    where exchange_rate_timestamp between '2024-12-01' and '2025-04-01'
),
     fx_rates as (
         select fx_a.exchange_rate_timestamp,
                fx_a.destination_currency as source_currency,
                fx_b.destination_currency as destination_currency,
                div0(fx_b.mid, fx_a.mid)          as mid,
                div0(fx_b.bid, fx_a.ask)          as bid, -- Worth case for buying
                div0(fx_b.ask, fx_a.bid)          as ask -- Worth case for selling

         from load_fx_rate fx_a
                  left join load_fx_rate fx_b on fx_a.exchange_rate_timestamp = fx_b.exchange_rate_timestamp
         where fx_a.destination_currency != fx_b.destination_currency
     ),
     withdrawal as (
         select
             *
         from analytics.finance.contractor_withdrawals_fintech_margin
         where fx_payout_spread_revenue_usd != 0
           and withdrawal_paid_at between '2025-01-01' and '2025-04-01'
     ),
     withdrawal_with_closest_fx as (
         select
             datediff('seconds', fx.exchange_rate_timestamp, payment_created_at) as seconds_diff,
             row_number() over (partition by withdrawal_id order by seconds_diff) as rn_closest_exchange_rate,
             concat(source_currency, '_', destination_currency) as currency_pair,
             *

         from withdrawal
                  left join fx_rates as fx on
             date_trunc('hour', payment_created_at) = date_trunc('hour', exchange_rate_timestamp)
                 and fx.destination_currency = withdrawal.final_withdrawal_currency
                 and fx.source_currency=withdrawal.initial_withdrawal_currency
         where seconds_diff > 0
         qualify rn_closest_exchange_rate = 1
     ),
     final as (
         select
             (1 - (mid / ask)) * 100 as relative_ask_to_mid_diff,
             (1 - (mid / bid)) * 100 as relative_bid_to_mid_diff,
             initial_withdrawal_amount_usd,
             initial_withdrawal_amount_usd * abs(relative_bid_to_mid_diff / 100) as extra_bid_income_usd,
             initial_withdrawal_amount_usd * abs(relative_ask_to_mid_diff / 100) as extra_ask_income_usd,

             *

         from withdrawal_with_closest_fx
     )
-- select * from final where relative_bid_to_mid_diff > 0
-- select
--     round(abs(relative_bid_to_mid_diff), 2),
--     count(*)
-- from final group by all;
-- select * from final limit 10;
select sum(extra_ask_income_usd), sum(extra_bid_income_usd), avg(relative_ask_to_mid_diff), avg(relative_bid_to_mid_diff) from final group by all;
