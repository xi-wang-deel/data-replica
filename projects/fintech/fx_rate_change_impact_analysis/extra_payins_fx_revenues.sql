-- Estimate the extra revenues of changing the FX rate from mid to bid/ask
with load_fx_rate as (
    select
        *
    from raw.deel_fx_rate_mesh.exchange_rate_time_series
    where exchange_rate_timestamp between '2025-01-01' and '2025-04-01'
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
     invoices as (
         select
             parent.issued_at as parent_invoice_issued_at,
             parent.type,
             parent.payment_method,
             iff(parent.payment_currency = 'USDC', 'USD', parent.payment_currency) as payment_currency,
             iff(child.currency = 'USDC', 'USD', child.currency) as currency,
             child.amount_usd as child_amount_usd,
             iff(child.currency in ('USD', 'USDC'), 1, parent.currency_rates['rates'][child.currency])::numeric(38, 8) as parent_fx_rate,
             iff(child.payment_currency in ('USD', 'USDC'), 1, parent.currency_rates['rates'][child.payment_currency])::numeric(38, 8) as parent_payment_fx_rate,
             parent.fx_fees_params as fx_fees_params,
             parent.invoice_id as parent_invoice_id,
             parent.admin_dash_link as parent_admin_dash_link,
             child.invoice_id as child_invoice_id,
             parent.exchange_fee/iff(parent.payment_currency in ('USD', 'USDC'), 1, parent.currency_rates['rates'][parent.payment_currency]) as parent_exchange_fee_usd,


             -- this is the calculation
             ifnull(parent.fx_fees_params[child.currency]['fixed'], parent.fx_fees_params['default']['fixed'])::number(36, 2) as fixed_fee_usd,
             ifnull(parent.fx_fees_params[child.currency]['variable'], parent.fx_fees_params['default']['variable']) as variable_fee_rate_pct,

             variable_fee_rate_pct * child.amount_usd as variable_fee_usd,
             fixed_fee_usd + variable_fee_usd as child_exchange_fee_usd

         from analytics.core.dim_child_invoices as child
                  left join analytics.core.dim_payment_statements as parent
                            on child.parent_invoice_id = parent.invoice_id
         where true
           and iff(parent.payment_currency = 'USDC', 'USD', parent.payment_currency) != iff(child.currency = 'USDC', 'USD', child.currency)
           and child.status = 'paid'
           and child.type not in ('CREDIT_NOTE', 'CREDIT_STATEMENT')
           and parent.issued_at between '2025-01-01' and '2025-04-01'
           and parent.exchange_fee > 0
         -- and parent.invoice_id = 26930173
     ),
     invoice_with_closest_fx as (
         select
             datediff('seconds', fx_ts.exchange_rate_timestamp, parent_invoice_issued_at) as seconds_diff,
             row_number() over (partition by child_invoice_id order by seconds_diff) as rn_closest_exchange_rate,
             fx_ts.bid as fx_bid,
             fx_ts.mid as fx_mid,
             fx_ts.ask as fx_ask,
             *

         from invoices
                  left join fx_rates as fx_ts on
             date_trunc('hour', parent_invoice_issued_at) = date_trunc('hour', fx_ts.exchange_rate_timestamp)
                 and fx_ts.destination_currency = invoices.currency
                 and fx_ts.source_currency = invoices.payment_currency
         where seconds_diff > 0
         qualify rn_closest_exchange_rate = 1
     ),
     final as (
         select
             (1 - (mid / parent_payment_fx_rate)) * 100 as relative_payment_fx_rate_diff,
             (1 - (mid / parent_fx_rate)) * 100 as relative_parent_fx_rate_diff,
             (1 - (mid / ask)) * 100 as relative_ask_to_mid_diff,
             (1 - (mid / bid)) * 100 as relative_bid_to_mid_diff,
             iff(bid = parent_payment_fx_rate, true, false) as is_fx_rate_match,
             child_amount_usd * abs(relative_bid_to_mid_diff / 100) as extra_bid_income_usd,
             child_amount_usd * abs(relative_ask_to_mid_diff / 100) as extra_ask_income_usd,
             *

         from invoice_with_closest_fx
         order by abs(relative_payment_fx_rate_diff) desc
     )
-- select * from final order by extra_bid_income_usd DESC;
select sum(extra_ask_income_usd), sum(extra_bid_income_usd), avg(relative_ask_to_mid_diff), avg(relative_bid_to_mid_diff) from final group by all;