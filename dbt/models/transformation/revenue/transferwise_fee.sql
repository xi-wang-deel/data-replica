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
  select tr.id transaction_id, tr.created_at, tr.user_id, c.team_id, w.paid_at, tr.currency, w.revenue, tf.fee::numeric(38,8) as fee, tf.flat_fee::numeric(38,8) as flat_fee, w.payload, tf.transaction_currency,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate
  from {{ref('public_transactions')}} tr
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  left join {{ref('public_contracts')}} c on c.id = tr.contract_id
  left join fees_params1 tf on w.payload['currency'] = tf.withdrawal_currency and tr.currency = tf.transaction_currency
  where tr.created_at >= '2019-01-01' and tr.created_at < '2020-06-01'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'bank_transfer'
    and w.payload['transferwise'] is not null
    and w.status = 'paid'
),
v1b as (
  select tr.id transaction_id, tr.created_at, tr.user_id, c.team_id, w.paid_at, tr.currency, w.revenue, w.payload,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate
  from {{ref('public_transactions')}} tr
  left join {{ref('public_contracts')}} c on c.id = tr.contract_id
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  where tr.created_at >= '2019-01-01' and tr.created_at < '2020-06-01'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'transferwise'
    and w.status = 'paid'
),
v2 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, c.team_id, w.paid_at, tr.currency, w.revenue, tf.fee::numeric(38,8) as fee, tf.flat_fee::numeric(38,8) as flat_fee, w.payload, tf.transaction_currency,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate
  from {{ref('public_transactions')}} tr
  left join {{ref('public_contracts')}} c on c.id = tr.contract_id
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  left join fees_params2 tf on w.payload['currency'] = tf.withdrawal_currency and tr.currency = tf.transaction_currency
  where tr.created_at >= '2020-06-01' and tr.created_at < '2020-10-01'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'bank_transfer'
    and w.payload['transferwise'] is not null
    and w.status = 'paid'
),
v2b as (
  select tr.id transaction_id, tr.created_at, tr.user_id, c.team_id, w.paid_at, tr.currency, w.revenue, w.payload,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate
  from {{ref('public_transactions')}} tr
  left join {{ref('public_contracts')}} c on c.id = tr.contract_id
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  where tr.created_at >= '2020-06-01' and tr.created_at < '2020-10-01'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'transferwise'
    and w.status = 'paid'
),
v3 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, c.team_id, w.paid_at, tr.currency, w.revenue, tf.fee::numeric(38,8) as fee, tf.flat_fee::numeric(38,8) as flat_fee, w.payload, tf.transaction_currency,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate
  from {{ref('public_transactions')}} tr
  left join {{ref('public_contracts')}} c on c.id = tr.contract_id
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  left join fees_params3 tf on w.payload['currency'] = tf.withdrawal_currency and tr.currency = tf.transaction_currency
  where tr.created_at >= '2020-10-01' and tr.created_at < '2021-04-28'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'bank_transfer'
    and w.payload['transferwise'] is not null
    and w.status = 'paid'
),
v3b as (
  select tr.id transaction_id, tr.created_at, tr.user_id, c.team_id, w.paid_at, tr.currency, w.revenue, w.payload,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate
  from {{ref('public_transactions')}} tr
  left join {{ref('public_contracts')}} c on c.id = tr.contract_id
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  left join fees_params3 tf on w.payload['currency'] = tf.withdrawal_currency and tr.currency = tf.transaction_currency
  where tr.created_at >= '2020-10-01' and tr.created_at < '2021-04-28'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'transferwise'
    and w.status = 'paid'
)

select 30 as revenue_stream_id, transaction_id, user_id, team_id, paid_at, currency, amount, fx_rate,
       round(case
                when currency = 'USD' and payload['currency'] = 'USD' and payload['type'] = 'swift_code' THEN (4.6 / fx_rate)
                when transaction_currency IS NOT NULL THEN (flat_fee + coalesce(abs(amount) * fee, 0)) / fx_rate
            else  0
            end,2) as amount_usd, 'transferwise_bank_transfer' as version
from v1
union all
select 30 as revenue_stream_id, transaction_id, user_id, team_id, paid_at, currency, amount, fx_rate,
       round(case when currency = 'USD' and payload['currency'] = 'USD'  and payload['type'] = 'swift_code' THEN (4.6 / fx_rate)
            else  0
            end,2) as amount_usd, 'transferwise_tr' as version
from v1b

union all
select 30 as revenue_stream_id, transaction_id, user_id, team_id, paid_at, currency, amount, fx_rate,
       round(case when currency = 'USD' and payload['currency'] = 'USD' and payload['type'] = 'swift_code' THEN (4.6 / fx_rate)
            when transaction_currency IS NOT NULL THEN (flat_fee + coalesce(abs(amount) * fee, 0)) / fx_rate
            else  0
            end,2) as amount_usd, 'transferwise20200601_bank_transfer' as version
from v2
union all
select 30 as revenue_stream_id, transaction_id, user_id, team_id, paid_at, currency, amount, fx_rate,
       round(case when currency = 'USD' and payload['currency'] = 'USD'  and payload['type'] = 'swift_code' THEN (4.6 / fx_rate)
            else  0
            end,2) as amount_usd, 'transferwise20200601_tr' as version
from v2b

union all
select 30 as revenue_stream_id, transaction_id, user_id, team_id, paid_at, currency, amount, fx_rate,
       round(case
            when revenue is not null then revenue
            when currency = 'USD' and payload['currency'] = 'USD' and payload['type'] = 'swift_code' THEN (4.6 / fx_rate)
            when transaction_currency IS NOT NULL THEN (flat_fee + coalesce(abs(amount) * fee, 0)) / fx_rate
            else  0
            end,2) as amount_usd, 'transferwise20201001_bank_transfer' as version
from v3
union all
select 30 as revenue_stream_id, transaction_id, user_id, team_id, paid_at, currency, amount, fx_rate,
       round(case
            when revenue is not null then revenue
            when currency = 'USD' and payload['currency'] = 'USD' and payload['type'] = 'swift_code' THEN (4.6 / fx_rate)
            else  0
            end,2) as amount_usd, 'transferwise20201001_tr' as version
from v3b

/*
-- COMPARISON new VS old
with old as (
    select to_char(TRANSACTIONAT::date, 'YYYY-MM') transaction_date, type, count(1) cnt, sum(amount) amount_usd
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'transferwiseFee' and amount <> 0
    group by 1,2
), new as (
    select to_char(paid_at, 'YYYY-MM') paid_date, revenue_stream, count(1) cnt, sum(amount_usd) amount_usd
    from dev_transformation.dbt_revenue.transferwise_fee
    where paid_at < '2021-08-01' and amount_usd <> 0
    group by 1,2
)
select new.paid_date, new.amount_usd, old.transaction_date, old.amount_usd, new.amount_usd - old.amount_usd as diff, new.cnt - old.cnt cnt_diff
from new
full outer join old on old.transaction_date = new.paid_date and old.type = new.revenue_stream
order by 1
;


-- TEST 1: different amounts
select old.INTERNALTRANSACTIONID, old.createdat, old.paidat, old.amount old_amount, new.paid_at, new.amount_usd new_amount, new.amount_usd - old.amount diff, new.version
from dev_transformation.dbt_revenue.transferwise_fee new
join DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES old on old.INTERNALTRANSACTIONID = new.TRANSACTION_ID
where old.type = new.REVENUE_STREAM
and old.amount <> new.amount_usd;


-- TEST 2: are there any transactions that are in the new table and were not in the old one?
with old as (
    select *
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'transferwiseFee' and amount <> 0
), new as (
    select *
    from dev_transformation.dbt_revenue.transferwise_fee
    where paid_at < '2021-08-01' and amount_usd <> 0
)
select new.transaction_id, to_char(new.paid_at, 'YYYY-MM-DD') paid_at, new.user_id, new.currency, new.amount_usd
from new
left join old on old.internaltransactionid = new.transaction_id
where old.internaltransactionid is null
order by 2 asc;


-- TEST 3: are there any missing transactions in the new table
with old as (
    select *
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'transferwiseFee' and amount <> 0
), new as (
    select *
    from dev_transformation.dbt_revenue.transferwise_fee
    where paid_at < '2021-08-01' and amount_usd <> 0
)

select distinct old.internaltransactionid as transactionid, to_char(old.transactionat::date, 'YYYY-MM-DD') transactionat, to_char(old.paidat::date,'YYYY-MM-DD') paidat, to_char(tr.deleted_at::date,'YYYY-MM-DD') transaction_deleted_date, old.amount, old.userid
from old
left join new on new.transaction_id = old.internaltransactionid
left join raw.postgres_rds_public.transaction tr on tr.id = old.internaltransactionid
where new.transaction_id is null
and tr.deleted_at is not null;
 */