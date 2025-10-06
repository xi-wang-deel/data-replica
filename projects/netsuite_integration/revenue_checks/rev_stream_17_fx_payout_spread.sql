-- NS taking into account cancelled withdrawals - in Looker status has to be paid
select comp.*, w.WITHDRAWAL_ID, w.STATUS
from ANALYTICS.DBT_NETSUITe.ns_revenue_check_stream_17 comp
join ANALYTICS.DBT_POSTGRES_RDS.FACT_WITHDRAWAL w on w.WITHDRAWAL_ID = comp.entity_id
where comp.revenue_month in ('2022-01-01', '2022-02-01', '2022-03-01', '2022-04-01')
and comp.looker_revenue is null and comp.ns_revenue is not null;


select comp.*
from ANALYTICS.DBT_NETSUITe.ns_revenue_check_stream_17 comp
where comp.revenue_month in ('2022-01-01', '2022-02-01', '2022-03-01', '2022-04-01')
and comp.looker_revenue is not null and comp.ns_revenue is null
and comp.looker_revenue > 0;

