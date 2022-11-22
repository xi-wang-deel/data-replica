select *
from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
where fr.INVOICE_ID = 4133215 and REVENUE_IN_USD <> 0;

select *
from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
where fr.INVOICE_ID in (4046130, 4133215) and fr.REVENUE_IN_USD <> 0;

select *
from DEV_TRANSFORMATION.DBT_REVENUE.refunded_invoices;

select *
from DEV_TRANSFORMATION.DBT_REVENUE.REV_FX_PAY_IN_SPREAD rev
where rev.INVOICE_ID in (4046130, 4133215);

select *
from DEV_TRANSFORMATION.DBT_REVENUE.REV_FX_PAY_IN_SPREAD rev
where refunded_exchange_fee > 0;

select ref.*, count(1), round(sum(fr.REVENUE_IN_USD)) as REVENUE_IN_USD
from DEV_TRANSFORMATION.DBT_REVENUE.refunded_invoices ref
left join ANALYTICS.DBT_REVENUE.FACT_REVENUES fr on fr.INVOICE_ID = ref.root_invoice_id
group by 1,2,3,4,5,6,7,8,9
order by 11 desc nulls last;


select ref.root_invoice_id, ref.amount, fr.REVENUE_IN_USD, fr.*
from DEV_TRANSFORMATION.DBT_REVENUE.refunded_invoices ref
join ANALYTICS.DBT_REVENUE.FACT_REVENUES fr on fr.INVOICE_ID = ref.root_invoice_id
where fr.REVENUE_IN_USD <> 0
order by 1;

select org.NAME, -1*sum(refunded_exchange_fee), to_char(max(rev.PAID_AT), 'YYYY-MM') when_cut
from DEV_TRANSFORMATION.DBT_REVENUE.REV_FX_PAY_IN_SPREAD rev
join ANALYTICS.DBT_POSTGRES_RDS.DIM_TEAM tt on tt.TEAM_ID = rev.TEAM_ID
join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = tt.ORGANIZATION_ID
where refunded_exchange_fee > 0
group by 1
order by 2 asc;

select to_char(rev.PAID_AT, 'YYYY-MM') rev_month, -1*sum(refunded_exchange_fee)
from DEV_TRANSFORMATION.DBT_REVENUE.REV_FX_PAY_IN_SPREAD rev
where refunded_exchange_fee > 0
group by 1
order by 1 desc;


select va.*
from ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org
join OUTBOUND_INTEGRATIONS.DBT_VITALLY.VITALLY_ACCOUNTS va on va.ORGANIZATION_ID = org.ORGANIZATION_ID
where org.name = 'Agents Only';

select STATUS, to_char(PAID_AT, 'YYYY-MM'), to_char(ISSUED_AT, 'YYYY-MM'), count(1)
from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES
where ORGANIZATION_ID = 29224
group by 1,2,3
order by 1, 2 desc, 3 desc