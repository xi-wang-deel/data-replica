{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with fees_params1 as (
                    select t.* from (values
                        ('USD', 'USD', 1.40, 0.0000),
                    ('AED', 'AED', 15.31, 0.0000),
                    ('AUD', 'AUD', 1.05, 0.0000),
                    ('CAD', 'CAD', 1.07, 0.0000),
                    ('CNY', 'CNY', 17.06, 0.0000),
                    ('EUR', 'EUR', 0.63, 0.0000),
                    ('EUR', 'HUF', 0.95, 0.0055),
                    ('GBP', 'GBP', 0.60, 0.0000),
                    ('HKD', 'HKD', 8.65, 0.0000),
                    ('ILS', 'ILS', 19.11, 0.0000),
                    ('INR', 'INR', 55.00, 0.0000),
                    ('JPY', 'JPY', 300.00, 0.0000),
                    ('PLN', 'PLN', 3.30, 0.0000),
                    ('SGD', 'SGD', 1.40, 0.0000),
                    ('USD', 'AED', 4.16, 0.0104),
                    ('USD', 'ARS', 2.21, 0.0145),
                    ('USD', 'AUD', 0.77, 0.0045),
                    ('USD', 'BGN', 0.92, 0.0060),
                    ('USD', 'CAD', 0.78, 0.0049),
                    ('USD', 'CHF', 0.94, 0.0049),
                    ('USD', 'CLP', 4.79, 0.0312),
                    ('USD', 'CNY', 2.50, 0.0119),
                    ('USD', 'CZK', 0.72, 0.0058),
                    ('USD', 'EGP', 3.78, 0.0099),
                    ('USD', 'EUR', 0.76, 0.0045),
                    ('USD', 'GBP', 0.80, 0.0045),
                    ('USD', 'GEL', 0.85, 0.0083),
                    ('USD', 'GHS', 3.56, 0.0155),
                    ('USD', 'HKD', 1.11, 0.0049),
                    ('USD', 'HUF', 1.15, 0.0059),
                    ('USD', 'IDR', 1.17, 0.0054),
                    ('USD', 'ILS', 5.69, 0.0080),
                    ('USD', 'INR', 0.75, 0.0060),
                    ('USD', 'JPY', 2.84, 0.0064),
                    ('USD', 'KES', 2.87, 0.0086),
                    ('USD', 'KRW', 2.29, 0.0087),
                    ('USD', 'LKR', 1.35, 0.0082),
                    ('USD', 'MAD', 3.00, 0.0121),
                    ('USD', 'MXN', 0.93, 0.0074),
                    ('USD', 'MYR', 0.88, 0.0060),
                    ('USD', 'NGN', 0.95, 0.0061),
                    ('USD', 'NOK', 1.14, 0.0060),
                    ('USD', 'NPR', 3.08, 0.0080),
                    ('USD', 'NZD', 0.98, 0.0051),
                    ('USD', 'PEN', 2.97, 0.0206),
                    ('USD', 'PHP', 1.12, 0.0059),
                    ('USD', 'PLN', 0.90, 0.0055),
                    ('USD', 'RON', 1.24, 0.0056),
                    ('USD', 'RUB', 2.46, 0.0090),
                    ('USD', 'SEK', 1.20, 0.0048),
                    ('USD', 'THB', 1.89, 0.0066),
                    ('USD', 'TRY', 1.69, 0.0069),
                    ('USD', 'UAH', 0.60, 0.0233),
                    ('USD', 'VND', 2.77, 0.0090),
                    ('USD', 'ZAR', 5.66, 0.0073)
                    ) as t(transaction_currency, withdrawal_currency, flat_fee, fee)),

fees_params2 as (
                    select t.* from (values
                        ('USD', 'USD', 1.40, 0.0000),
                    ('AED', 'AED', 15.31, 0.0000),
                    ('AUD', 'AUD', 1.05, 0.0000),
                    ('CAD', 'CAD', 1.07, 0.0000),
                    ('CNY', 'CNY', 17.06, 0.0000),
                    ('EUR', 'EUR', 0.63, 0.0000),
                    ('EUR', 'HUF', 0.95, 0.0055),
                    ('GBP', 'GBP', 0.60, 0.0000),
                    ('HKD', 'HKD', 8.65, 0.0000),
                    ('ILS', 'ILS', 19.11, 0.0000),
                    ('INR', 'INR', 55.00, 0.0000),
                    ('JPY', 'JPY', 300.00, 0.0000),
                    ('PLN', 'PLN', 3.30, 0.0000),
                    ('SGD', 'SGD', 1.40, 0.0000),
                    ('USD', 'AED', 4.16, 0.0104),
                    ('USD', 'ARS', 2.21, 0.0145),
                    ('USD', 'AUD', 0.77, 0.0045),
                    ('USD', 'BGN', 0.92, 0.0060),
                    ('USD', 'CAD', 0.78, 0.0049),
                    ('USD', 'CHF', 0.94, 0.0049),
                    ('USD', 'CLP', 4.79, 0.0312),
                    ('USD', 'CNY', 2.50, 0.0119),
                    ('USD', 'CZK', 0.72, 0.0058),
                    ('USD', 'EGP', 3.78, 0.0099),
                    ('USD', 'EUR', 0.76, 0.0045),
                    ('USD', 'GBP', 0.80, 0.0045),
                    ('USD', 'GEL', 0.85, 0.0083),
                    ('USD', 'GHS', 3.56, 0.0155),
                    ('USD', 'HKD', 1.11, 0.0049),
                    ('USD', 'HUF', 1.15, 0.0059),
                    ('USD', 'IDR', 1.17, 0.0054),
                    ('USD', 'ILS', 5.69, 0.0080),
                    ('USD', 'INR', 0.75, 0.0060),
                    ('USD', 'JPY', 2.84, 0.0064),
                    ('USD', 'KES', 2.87, 0.0086),
                    ('USD', 'KRW', 2.29, 0.0087),
                    ('USD', 'LKR', 1.35, 0.0082),
                    ('USD', 'MAD', 3.00, 0.0121),
                    ('USD', 'MXN', 0.93, 0.0074),
                    ('USD', 'MYR', 0.88, 0.0060),
                    ('USD', 'NGN', 0.95, 0.0061),
                    ('USD', 'NOK', 1.14, 0.0060),
                    ('USD', 'NPR', 3.08, 0.0080),
                    ('USD', 'NZD', 0.98, 0.0051),
                    ('USD', 'PEN', 2.97, 0.0206),
                    ('USD', 'PHP', 1.12, 0.0059),
                    ('USD', 'PLN', 0.90, 0.0055),
                    ('USD', 'RON', 1.24, 0.0056),
                    ('USD', 'RUB', 2.46, 0.0090),
                    ('USD', 'SEK', 1.20, 0.0048),
                    ('USD', 'THB', 1.89, 0.0066),
                    ('USD', 'TRY', 1.69, 0.0069),
                    ('USD', 'UAH', 0.60, 0.0233),
                    ('USD', 'VND', 2.77, 0.0090),
                    ('USD', 'ZAR', 5.66, 0.0073)
                    ) as t(transaction_currency, withdrawal_currency, flat_fee, fee)),

fees_params3 as (
                    select t.* from (values
                        ('AED', 'AED', 15.31, 0.0000),
                    ('AUD', 'AUD', 1.05, 0.0000),
                    ('CHF', 'CHF', 0.85, 0.0000),
                    ('CAD', 'CAD', 1.07, 0.0000),
                    ('CNY', 'CNY', 8.88, 0.0000),
                    ('EUR', 'EUR', 0.63, 0.0000),
                    ('GBP', 'GBP', 0.60, 0.0000),
                    ('HKD', 'HKD', 8.65, 0.0000),
                    ('ILS', 'ILS', 19.11, 0.0000),
                    ('INR', 'INR', 52.98, 0.0000),
                    ('JPY', 'JPY', 300.00, 0.0000),
                    ('NZD', 'NZD', 1.45, 0.0000),
                    ('PLN', 'PLN', 3.30, 0.0000),
                    ('SGD', 'SGD', 1.40, 0.0000),
                    ('USD', 'USD', 1.40, 0.0000),
                    ('ZAR', 'ZAR', 94.52, 0.0000),
                    ('CNY', 'USD', 9.50, 0.0055),
                    ('EUR', 'AED', 3.55, 0.0100),
                    ('EUR', 'AUD', 0.64, 0.0041),
                    ('EUR', 'BGN', 0.77, 0.0056),
                    ('EUR', 'CHF', 0.79, 0.0045),
                    ('EUR', 'CZK', 0.59, 0.0054),
                    ('EUR', 'GBP', 0.65, 0.0041),
                    ('EUR', 'HUF', 0.95, 0.0055),
                    ('EUR', 'IDR', 0.98, 0.0036),
                    ('EUR', 'ILS', 4.75, 0.0076),
                    ('EUR', 'MYR', 0.58, 0.0056),
                    ('GBP', 'CAD', 0.62, 0.0039),
                    ('GBP', 'EUR', 0.58, 0.0035),
                    ('GBP', 'UAH', 0.45, 0.0223),
                    ('GBP', 'VND', 2.15, 0.0060),
                    ('GBP', 'ZAR', 4.44, 0.0063),
                    ('MXN', 'CAD', 17.61, 0.0059),
                    ('USD', 'AED', 4.16, 0.0102),
                    ('USD', 'ARS', 2.14, 0.0143),
                    ('USD', 'AUD', 0.76, 0.0043),
                    ('USD', 'BGN', 0.90, 0.0058),
                    ('USD', 'CAD', 0.80, 0.0047),
                    ('USD', 'CHF', 0.92, 0.0047),
                    ('USD', 'CLP', 4.84, 0.0310),
                    ('USD', 'CNY', 1.30, 0.0115),
                    ('USD', 'COP', 1.29, 0.0202),
                    ('USD', 'CZK', 0.69, 0.0056),
                    ('USD', 'EGP', 3.81, 0.0097),
                    ('USD', 'EUR', 0.74, 0.0043),
                    ('USD', 'GBP', 0.77, 0.0043),
                    ('USD', 'GEL', 0.81, 0.0081),
                    ('USD', 'GHS', 3.54, 0.0153),
                    ('USD', 'HKD', 1.11, 0.0047),
                    ('USD', 'HUF', 1.11, 0.0057),
                    ('USD', 'IDR', 1.15, 0.0038),
                    ('USD', 'ILS', 5.58, 0.0078),
                    ('USD', 'INR', 0.72, 0.0053),
                    ('USD', 'JPY', 2.84, 0.0062),
                    ('USD', 'KES', 2.86, 0.0084),
                    ('USD', 'KRW', 1.90, 0.0075),
                    ('USD', 'LKR', 1.26, 0.0059),
                    ('USD', 'MAD', 2.94, 0.0119),
                    ('USD', 'MXN', 0.93, 0.0072),
                    ('USD', 'MYR', 0.68, 0.0058),
                    ('USD', 'NGN', 0.95, 0.0059),
                    ('USD', 'NOK', 1.07, 0.0058),
                    ('USD', 'NPR', 3.07, 0.0078),
                    ('USD', 'NZD', 0.96, 0.0049),
                    ('USD', 'PEN', 2.91, 0.0204),
                    ('USD', 'PHP', 1.12, 0.0057),
                    ('USD', 'PLN', 0.86, 0.0053),
                    ('USD', 'RON', 1.20, 0.0054),
                    ('USD', 'RUB', 2.34, 0.0088),
                    ('USD', 'SEK', 1.16, 0.0046),
                    ('USD', 'THB', 1.40, 0.0059),
                    ('USD', 'TRY', 1.62, 0.0067),
                    ('USD', 'UAH', 0.59, 0.0231),
                    ('USD', 'VND', 2.76, 0.0068),
                    ('USD', 'ZAR', 5.69, 0.0071)
                    ) as t(transaction_currency, withdrawal_currency, flat_fee, fee)),

 v1 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, w.paid_at, tr.currency, w.revenue, tf.fee::float as fee, tf.flat_fee::float as flat_fee, w.payload, tf.transaction_currency,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate
  from {{ref('public_transactions')}} tr
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  left join fees_params1 tf on w.payload['currency'] = tf.withdrawal_currency and tr.currency = tf.transaction_currency
  where tr.created_at >= '2019-01-01' and tr.created_at < '2020-06-01'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'bank_transfer'
    and w.payload['transferwise'] is not null
    and w.status = 'paid'
),
v1b as (
  select tr.id transaction_id, tr.created_at, tr.user_id, w.paid_at, tr.currency, w.revenue, w.payload,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate
  from {{ref('public_transactions')}} tr
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  where tr.created_at >= '2019-01-01' and tr.created_at < '2020-06-01'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'transferwise'
    and w.status = 'paid'
),
v2 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, w.paid_at, tr.currency, w.revenue, tf.fee::float as fee, tf.flat_fee::float as flat_fee, w.payload, tf.transaction_currency,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate
  from {{ref('public_transactions')}} tr
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  left join fees_params2 tf on w.payload['currency'] = tf.withdrawal_currency and tr.currency = tf.transaction_currency
  where tr.created_at >= '2020-06-01' and tr.created_at < '2020-10-01'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'bank_transfer'
    and w.payload['transferwise'] is not null
    and w.status = 'paid'
),
v2b as (
  select tr.id transaction_id, tr.created_at, tr.user_id, w.paid_at, tr.currency, w.revenue, w.payload,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate
  from {{ref('public_transactions')}} tr
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  where tr.created_at >= '2020-06-01' and tr.created_at < '2020-10-01'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'transferwise'
    and w.status = 'paid'
),
v3 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, w.paid_at, tr.currency, w.revenue, tf.fee::float as fee, tf.flat_fee::float as flat_fee, w.payload, tf.transaction_currency,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate
  from {{ref('public_transactions')}} tr
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  left join fees_params3 tf on w.payload['currency'] = tf.withdrawal_currency and tr.currency = tf.transaction_currency
  where tr.created_at >= '2020-10-01' and tr.created_at < '2021-04-28'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'bank_transfer'
    and w.payload['transferwise'] is not null
    and w.status = 'paid'
),
v3b as (
  select tr.id transaction_id, tr.created_at, tr.user_id, w.paid_at, tr.currency, w.revenue, w.payload,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate
  from {{ref('public_transactions')}} tr
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  left join fees_params3 tf on w.payload['currency'] = tf.withdrawal_currency and tr.currency = tf.transaction_currency
  where tr.created_at >= '2020-10-01' and tr.created_at < '2021-04-28'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'transferwise'
    and w.status = 'paid'
)

select 'transferwiseFee' as revenue_stream, transaction_id, user_id, paid_at, currency, amount, fx_rate,
       case when currency = 'USD'and payload['type'] = 'swift_code' THEN (4.6 / fx_rate)
            when transaction_currency IS NOT NULL THEN (flat_fee + coalesce(amount * fee, 0) / fx_rate)
            else  0
            end as amount_usd, 'transferwise' as version
from v1
union all
select 'transferwiseFee' as revenue_stream, transaction_id, user_id, paid_at, currency, amount, fx_rate,
       case when currency = 'USD'and payload['currency'] = 'USD'  and payload['type'] = 'swift_code' THEN (4.6 / fx_rate)
            else  0
            end as amount_usd, 'transferwise' as version
from v1b
union all
select 'transferwiseFee' as revenue_stream, transaction_id, user_id, paid_at, currency, amount, fx_rate,
       case when currency = 'USD'and payload['type'] = 'swift_code' THEN (4.6 / fx_rate)
            when transaction_currency IS NOT NULL THEN (flat_fee + coalesce(amount * fee, 0) / fx_rate)
            else  0
            end as amount_usd, 'transferwise20200601' as version
from v2
union all
select 'transferwiseFee' as revenue_stream, transaction_id, user_id, paid_at, currency, amount, fx_rate,
       case when currency = 'USD'and payload['currency'] = 'USD'  and payload['type'] = 'swift_code' THEN (4.6 / fx_rate)
            else  0
            end as amount_usd, 'transferwise20200601' as version
from v2b
union all
select 'transferwiseFee' as revenue_stream, transaction_id, user_id, paid_at, currency, amount, fx_rate,
       case when currency = 'USD'and payload['type'] = 'swift_code' THEN (4.6 / fx_rate)
            when transaction_currency IS NOT NULL THEN (flat_fee + coalesce(amount * fee, 0) / fx_rate)
            else  0
            end as amount_usd, 'transferwise20201001' as version
from v3
union all
select 'transferwiseFee' as revenue_stream, transaction_id, user_id, paid_at, currency, amount, fx_rate,
       case when currency = 'USD'and payload['currency'] = 'USD'  and payload['type'] = 'swift_code' THEN (4.6 / fx_rate)
            else  0
            end as amount_usd, 'transferwise20201001' as version
from v3b

/*
TEST: New VS OLD data: https://docs.google.com/spreadsheets/d/1VSyZBZ6AHQBI5OYT2RpkSY3G3CyV1RfNC1-aQYzf448/edit#gid=0
NEW:
    select to_char(PAID_AT, 'YYYY-MM'), sum(amount_usd)
    from analytics.dbt_revenue.fact_revenues
    where revenue_stream = 'saasFees'
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'saasFees'
    group by 1
    order by 1
 */