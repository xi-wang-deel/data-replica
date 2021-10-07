create table metabase_precalculations.d55_finance_revenue_with_deel_shield_split_tmp as
select
to_date(cast(date((a."transactionAt")) as TEXT),'YYYY-MM-01') as year_mon,
case when (a.type = 'saasFees' or a.type = 'serviceFees') and te."name" like '%Deel Shield%' then 'deelShield' else a.type end as type,
sum(a.amount) as total_revenue_usd
from "revenues_rds"."Revenues" a
left join rds.transaction t on a."internalTransactionId" = t.id
left join rds.invoice i on t.item_id ~ '^\d+$'AND t.item_id = i.id::text
left join rds."Teams" te on i.team_id = te.id
where a."deletedAt" is null
group by 1,2;

drop table if exists metabase_precalculations.d55_finance_revenue_with_deel_shield_split;
create table metabase_precalculations.d55_finance_revenue_with_deel_shield_split as select * from metabase_precalculations.d55_finance_revenue_with_deel_shield_split_tmp;
drop table metabase_precalculations.d55_finance_revenue_with_deel_shield_split_tmp;