{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "transform"]
) }}

with base as (
    select
    fr.organization_id,
    case when fc.contract_type = 'eor' then 'EOR' else 'SaaS' end as revenue_type,
    sum(case when fr.revenue_date between date_trunc(month, current_date() - interval '2 month') and date_trunc(month, current_date() - interval '1 month') - interval '1 day' then fr.revenue_in_usd else 0 end) as amount_usd_month_2,
    sum(case when fr.revenue_date between date_trunc(month, current_date() - interval '1 month') and date_trunc(month, current_date()) - interval '1 day' then fr.revenue_in_usd else 0 end) as amount_usd_month_1,
    sum(case when fr.revenue_date between date_trunc(month, current_date()) and date_trunc(month, current_date() + interval '1 month') - interval '1 day' then fr.revenue_in_usd else 0 end) as amount_usd_month_0
  from {{ ref('fact_revenues') }} fr
  left join {{ ref('fact_contracts') }} fc on fc.contract_id = fr.contract_id
  where fr.revenue_date between date_trunc(month, current_date() - interval '2 month') and date_trunc(month, current_date() + interval '1 month') - interval '1 day'
  group by 1,2
),

base2 as (
  select
  a.organization_id,
  org.name,
  a.revenue_type,
  a.amount_usd_month_2,
  a.amount_usd_month_1,
  a.amount_usd_month_0
  from base a
  left join {{ ref('dim_organization') }} org
    on a.organization_id = org.organization_id
),

teams as (
   select
    org.organization_id,
    org.csm,
    org.account_owner,
    org.legal_entity_country_code,
    org.billing_country_code,
    org.first_payment_date,
    case when fc.contract_type = 'eor' then 'EOR' else 'SaaS' end as revenue_type,
    round(sum(case when inv.last_due_date <= date_trunc(month, current_date() - interval '1 month') - interval '1 day' and inv.status = 'paid' then inv.amount_usd else 0 end)) as paid_gmv_usd_month_historically,
    round(sum(case when inv.last_due_date between date_trunc(month, current_date() - interval '2 month') and date_trunc(month, current_date() - interval '1 month') - interval '1 day' and inv.status = 'paid' then inv.amount_usd else 0 end)) as paid_gmv_usd_month_2,
    round(sum(case when inv.last_due_date between date_trunc(month, current_date() - interval '1 month') and date_trunc(month, current_date()) - interval '1 day' and inv.status = 'paid' then inv.amount_usd else 0 end)) as paid_gmv_usd_month_1,
    round(sum(case when inv.last_due_date between date_trunc(month, current_date()) and date_trunc(month, current_date() + interval '1 month') - interval '1 day' and inv.status = 'paid' then inv.amount_usd else 0 end)) as paid_gmv_usd_month_0,
    round(sum(case when inv.last_due_date <= date_trunc(month, current_date() - interval '1 month') - interval '1 day' and inv.status in ('pending', 'open') then inv.amount_usd else 0 end)) as to_pay_gmv_month_historically,
    round(sum(case when inv.last_due_date between date_trunc(month, current_date() - interval '2 month') and date_trunc(month, current_date() - interval '1 month') - interval '1 day' and inv.status in ('pending', 'open') then inv.amount_usd else 0 end)) as to_pay_gmv_month_2,
    round(sum(case when inv.last_due_date between date_trunc(month, current_date() - interval '1 month') and date_trunc(month, current_date()) - interval '1 day' and inv.status in ('pending', 'open') then inv.amount_usd else 0 end)) as to_pay_gmv_month_1,
    round(sum(case when inv.last_due_date between date_trunc(month, current_date()) and date_trunc(month, current_date() + interval '1 month') - interval '1 day' and inv.status in ('pending', 'open') then inv.amount_usd else 0 end)) as to_pay_gmv_month_0,
    round(sum(case when inv.last_due_date between date_trunc(month, current_date()) and current_date() - interval '1 day' and inv.status in ('pending', 'open') then inv.amount_usd else 0 end)) as to_pay_late_gmv_month_0,
    to_char(max(case when inv.last_due_date between date_trunc(month, current_date() - interval '2 month') and date_trunc(month, current_date() - interval '1 month') - interval '1 day' then inv.last_due_date end),'YYYY-MM-DD') as last_due_month_2,
    to_char(max(case when inv.last_due_date between date_trunc(month, current_date() - interval '1 month') and date_trunc(month, current_date()) - interval '1 day' then inv.last_due_date end),'YYYY-MM-DD') as last_due_month_1,
    to_char(max(case when inv.last_due_date between date_trunc(month, current_date()) and date_trunc(month, current_date() + interval '1 month') - interval '1 day' then inv.last_due_date end),'YYYY-MM-DD') as last_due_month_0
  from {{ ref('fact_invoice_components') }} inv
  join {{ ref('fact_invoice_real') }} fir on fir.invoice_id = inv.real_invoice_id
  left join {{ ref('fact_contracts') }} fc on fc.contract_id = inv.contract_id
  left join {{ ref('dim_team') }} te on te.team_id = inv.team_id
  left join {{ ref('dim_organization') }} org on org.organization_id = te.organization_id
  where inv.type = 'PAYMENT'
  group by 1,2,3,4,5,6,7
),

final_q as (
    select
    a.organization_id as org_id,
    a.name,
    b.csm,
    a.revenue_type,
    b.account_owner,
    ifnull(a.amount_usd_month_0, 0) as revenue_usd_month_0,
    ifnull(b.paid_gmv_usd_month_0, 0) as paid_gmv_usd_month_0,
    ifnull(b.to_pay_gmv_month_0, 0) as to_pay_gmv_month_0,
    ifnull(b.to_pay_late_gmv_month_0, 0) as to_pay_late_gmv_month_0,
    b.last_due_month_0,
    b.paid_gmv_usd_month_0 / nullif((b.paid_gmv_usd_month_0 + b.to_pay_gmv_month_0),0) as pct_paid_0,
    ifnull(a.amount_usd_month_1, 0) as revenue_usd_month_1,
    ifnull(b.paid_gmv_usd_month_1, 0) as paid_gmv_usd_month_1,
    ifnull(b.to_pay_gmv_month_1, 0) as to_pay_gmv_month_1,
    b.last_due_month_1,
    b.paid_gmv_usd_month_1 / nullif((b.paid_gmv_usd_month_1 + b.to_pay_gmv_month_1),0) as pct_paid_1,
    ifnull(a.amount_usd_month_2, 0) as revenue_usd_month_2,
    ifnull(b.paid_gmv_usd_month_2, 0) as paid_gmv_usd_month_2,
    ifnull(b.to_pay_gmv_month_2, 0) as to_pay_gmv_month_2,
    b.last_due_month_2,
    ifnull(b.paid_gmv_usd_month_historically, 0) as paid_gmv_usd_month_historically,
    ifnull(b.to_pay_gmv_month_historically, 0) as to_pay_gmv_month_historically,
    b.paid_gmv_usd_month_2 / nullif((b.paid_gmv_usd_month_2 + b.to_pay_gmv_month_2),0) as pct_paid_2,
    ifnull(b.to_pay_gmv_month_2 + b.to_pay_gmv_month_1 + b.to_pay_gmv_month_0, 0) as to_pay_gmv_total,
    (b.paid_gmv_usd_month_2 + b.paid_gmv_usd_month_1 + b.paid_gmv_usd_month_0) / nullif((b.paid_gmv_usd_month_2 + b.to_pay_gmv_month_2 + b.paid_gmv_usd_month_1 + b.to_pay_gmv_month_1 + b.paid_gmv_usd_month_0 + b.to_pay_gmv_month_0),0) as pct_paid_total
    from base2 a
    left join teams b
    on a.organization_id = b.organization_id and a.revenue_type = b.revenue_type
)

select *
from final_q
