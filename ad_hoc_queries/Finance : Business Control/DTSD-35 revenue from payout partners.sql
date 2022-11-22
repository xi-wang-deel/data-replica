select to_char(fx.PAID_AT, 'YYYY-MM') mth, ww.PAYMENT_METHOD, ww.USED_PSP, round(sum(fx.AMOUNT_USD)) revenue_usd
from TRANSFORMATION.DBT_REVENUE.REV_FX_PAY_OUT fx
join ANALYTICS.DBT_POSTGRES_RDS.FACT_WITHDRAWAL ww on ww.TRANSACTION_ID = fx.TRANSACTION_ID
where PAYMENT_TYPE in ('provider_fixed', 'provider_variable')
and fx.PAID_AT >= '2022-01-01'
group by 1,2,3
order by 1,2,3