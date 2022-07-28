-- NS taking into account cancelled withdrawals - in Looker status has to be paid

select comp.*, w.STATUS, w.PAID_AT
from ANALYTICS.DBT_NETSUITe.ns_revenue_check_stream_26 comp
join ANALYTICS.DBT_POSTGRES_RDS.FACT_WITHDRAWAL w on w.WITHDRAWAL_ID = comp.entity_id
where comp.revenue_month in ('2022-01-01', '2022-02-01', '2022-03-01', '2022-04-01')
and comp.looker_revenue is null and comp.ns_revenue is not null;

select *
from ANALYTICS.DBT_REVENUE.TRANSACTIONAL_REVENUE
where REVENUE_STREAM_ID = 26
and WITHDRAWAL_ID in (814141, 918217, 947118);


select w.WITHDRAWAL_ID, w.STATUS, w.PAID_AT, tr.TRANSACTION_ID, tr.TRANSACTION_TYPE
from ANALYTICS.DBT_POSTGRES_RDS.FACT_WITHDRAWAL w
left join ANALYTICS.DBT_POSTGRES_RDS.FACT_TRANSACTIONS tr on tr.TRANSACTION_ID = w.TRANSACTION_ID
where w.WITHDRAWAL_ID in (814141, 918217, 947118);


--