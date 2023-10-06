{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "daily", "transform"],
    enabled = false
) }}

with base as (
    select
    fr.organization_id,
    case when fc.contract_type = 'eor' then 'EOR' else 'SaaS' end as revenue_type,
    sum(case when fr.revenue_date::date <= date_trunc(month, current_date() - interval '1 month') - interval '1 day' then fr.revenue_in_usd else 0 end) as amount_usd_month_historically,
    sum(case when fr.revenue_date::date between date_trunc(month, current_date() - interval '1 month') and date_trunc(month, current_date()) - interval '1 day' then fr.revenue_in_usd else 0 end) as amount_usd_month_1,
    sum(case when fr.revenue_date::date between date_trunc(month, current_date()) and date_trunc(month, current_date() + interval '1 month') - interval '1 day' then fr.revenue_in_usd else 0 end) as amount_usd_month_0
  from {{ ref('fact_revenues') }} fr
  left join {{ ref('fact_contracts') }} fc on fc.contract_id = fr.contract_id
  group by 1,2
),

base2 as (
  select
    a.organization_id,
    org.name,
    org.csm,
    org.account_owner,
    org.legal_entity_country_code,
    org.billing_country_code,
    org.first_payment_date,
    a.revenue_type,
    a.amount_usd_month_historically,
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
    org.name,
    org.account_owner,
    org.legal_entity_country_code,
    org.billing_country_code,
    org.first_payment_date,
    case when fc.contract_type = 'eor' then 'EOR' else 'SaaS' end as revenue_type,
    -- PAYMENTS
    round(sum(case when inv.type = 'PAYMENT' and inv.paid_at::date <= date_trunc(month, current_date() - interval '1 month') - interval '1 day' and inv.status in ('paid', 'processing') then inv.amount_usd else 0 end)) as paid_gmv_usd_month_historically,
    round(sum(case when inv.type = 'PAYMENT' and inv.paid_at::date between date_trunc(month, current_date() - interval '1 month') and date_trunc(month, current_date()) - interval '1 day' and inv.status in ('paid', 'processing') then inv.amount_usd else 0 end)) as paid_gmv_usd_month_1,
    round(sum(case when inv.type = 'PAYMENT' and inv.paid_at::date between date_trunc(month, current_date()) and date_trunc(month, current_date() + interval '1 month') - interval '1 day' and inv.status in ('paid', 'processing') then inv.amount_usd else 0 end)) as paid_gmv_usd_month_0,
    round(sum(case when inv.type = 'PAYMENT' and inv.first_due_date::date <= date_trunc(month, current_date() - interval '1 month') - interval '1 day' and inv.status in ('pending', 'open') then inv.amount_usd else 0 end)) as to_pay_gmv_month_historically,
    round(sum(case when inv.type = 'PAYMENT' and inv.first_due_date::date between date_trunc(month, current_date() - interval '1 month') and date_trunc(month, current_date()) - interval '1 day' and inv.status in ('pending', 'open') then inv.amount_usd else 0 end)) as to_pay_gmv_month_1,
    round(sum(case when inv.type = 'PAYMENT' and inv.first_due_date::date between date_trunc(month, current_date()) and date_trunc(month, current_date() + interval '1 month') - interval '1 day' and inv.status in ('pending', 'open') then inv.amount_usd else 0 end)) as to_pay_gmv_month_0,
    round(sum(case when inv.type = 'PAYMENT' and inv.first_due_date::date between date_trunc(month, current_date()) and current_date() - interval '1 day' and inv.status in ('pending', 'open') then inv.amount_usd else 0 end)) as to_pay_late_gmv_month_0,
    to_char(max(case when inv.type = 'PAYMENT' then inv.first_due_date::date end), 'YYYY-MM-DD') as last_due_date,
    -- EOR DEPOSITS
    round(sum(case when inv.type = 'EOR_DEPOSIT' and fc.contract_type = 'eor' and inv.paid_at::date <= date_trunc(month, current_date() - interval '1 month') - interval '1 day' and inv.status in ('paid', 'processing') then inv.amount_usd else 0 end)) as paid_eor_deposit_historically,
    round(sum(case when inv.type = 'EOR_DEPOSIT' and fc.contract_type = 'eor' and inv.paid_at::date between date_trunc(month, current_date() - interval '1 month') and date_trunc(month, current_date()) - interval '1 day' and inv.status in ('paid', 'processing') then inv.amount_usd else 0 end)) as paid_eor_deposit_1,
    round(sum(case when inv.type = 'EOR_DEPOSIT' and fc.contract_type = 'eor' and inv.paid_at::date between date_trunc(month, current_date()) and date_trunc(month, current_date() + interval '1 month') - interval '1 day' and inv.status in ('paid', 'processing') then inv.amount_usd else 0 end)) as paid_eor_deposit_0

from {{ ref('fact_invoices') }} inv
  left join {{ ref('fact_invoices') }} fir on fir.invoice_id = inv.parent_invoice_id
  left join {{ ref('fact_contracts') }} fc on fc.contract_id = inv.contract_id
  left join {{ ref('dim_team') }} te on te.team_id = inv.team_id
  left join {{ ref('dim_organization') }} org on org.organization_id = te.organization_id
  where inv.parent_invoice_id is not null
    and inv.type in ('EOR_DEPOSIT', 'PAYMENT')
  group by 1,2,3,4,5,6,7,8
),

final_q as (
    select
    coalesce(a.organization_id, b.organization_id) as org_id,
    coalesce(a.name, b.name) as name,
    coalesce(a.csm, b.csm) as csm,
    coalesce(a.revenue_type, b.revenue_type) as revenue_type,
    coalesce(a.account_owner, b.account_owner) as account_owner,
    ifnull(a.amount_usd_month_0, 0) as revenue_usd_month_0,
    ifnull(b.paid_gmv_usd_month_0, 0) as paid_gmv_usd_month_0,
    ifnull(b.to_pay_gmv_month_0, 0) as to_pay_gmv_month_0,
    ifnull(b.to_pay_late_gmv_month_0, 0) as to_pay_late_gmv_month_0,
    ifnull(b.paid_eor_deposit_0, 0) as paid_eor_deposit_0,
    ifnull(a.amount_usd_month_1, 0) as revenue_usd_month_1,
    ifnull(b.paid_gmv_usd_month_1, 0) as paid_gmv_usd_month_1,
    ifnull(b.to_pay_gmv_month_1, 0) as to_pay_gmv_month_1,
    ifnull(b.paid_eor_deposit_1, 0) as paid_eor_deposit_1,
    ifnull(a.amount_usd_month_historically, 0) as revenue_usd_month_historically,
    b.last_due_date,
    ifnull(b.paid_gmv_usd_month_historically, 0) as paid_gmv_usd_month_historically,
    ifnull(b.to_pay_gmv_month_historically, 0) as to_pay_gmv_month_historically,
    ifnull(b.paid_eor_deposit_historically, 0) as paid_eor_deposit_historically,
    ifnull(b.to_pay_gmv_month_historically + b.to_pay_gmv_month_1 + b.to_pay_gmv_month_0, 0) as to_pay_gmv_total
    from base2 a
    full outer join teams b
    on a.organization_id = b.organization_id and a.revenue_type = b.revenue_type
)

select *
from final_q

