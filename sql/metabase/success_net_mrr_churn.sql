create table metabase_precalculations.success_net_mrr_churn_tmp as
/*
ALL VALUES ARE FLOAT_INTEREST ADJUSTED

NULLS:
- eorRevenues
- fxHedging
*/


with team_owners as (
    select distinct
    t."createdAt" as created_at,
    p.email,
    p.id,
    t.id as team_id,
    t.name
    from rds."Teams" t
    left join rds.profile p on t."ownerId" = p.id
),

summary as (
    select
    a."transactionAt",
    a.amount,
    a."userId",
    coalesce(tp.team_id, c.team_id, ci.team_id) as team_id
    from "revenues_rds"."Revenues" a
    left join (select "ProfileId", max("TeamId") as team_id from rds."TeamProfiles" group by 1) tp on a."userId" = tp."ProfileId"
    left join (select contractor_id, max(team_id) as team_id from rds.contract group by 1) c on a."userId" = c.contractor_id
    left join (select client_id, max(team_id) as team_id from rds.contract group by 1) ci on a."userId" = ci.client_id
    where "deletedAt" is null
    and type <> 'transferwiseFeeRealBatch'
    -- and a.type not in ('eorRevenues', 'fxHedging')
    -- and coalesce(tp.team_id, c.team_id, ci.team_id) is null
),

cohort_revenue as (
    select
    to_date(cast(date(("transactionAt")) as TEXT),'YYYY-MM-01') as year_mon,
    s.team_id,
    coalesce(town.email, p.email) as email,
    coalesce(town.created_at, p.created_at) as join_date,
    sum(s.amount) as total_revenue_usd
    from summary s
    left join team_owners town on s.team_id = town.team_id
    left join rds.profile p on s."userId" = p.id
    group by 1,2,3,4
    order by 1 desc
),

-- Transform to domain

domain_revenues as (
    select
    year_mon,
    total_revenue_usd as amount_usd_month,
    team_id,
    email,
        CASE
                WHEN split_part(split_part(email,'@', 2), '.', 1) = 'gmail' THEN email
                WHEN split_part(split_part(email,'@', 2), '.', 1) = 'yahoo' THEN email
                WHEN split_part(split_part(email,'@', 2), '.', 1) = 'letsdeel' THEN email
                WHEN split_part(split_part(email,'@', 2), '.', 1) = 'aol' THEN email
                WHEN split_part(split_part(email,'@', 2), '.', 1) = 'googlemail' THEN email
                WHEN split_part(split_part(email,'@', 2), '.', 1) = 'protonmail' THEN email
                WHEN split_part(split_part(email,'@', 2), '.', 1) = 'outlook' THEN email
                WHEN split_part(split_part(email,'@', 2), '.', 1) = 'hotmail' THEN email
                WHEN split_part(split_part(email,'@', 2), '.', 1) = 'mail' THEN email
                WHEN split_part(split_part(email,'@', 2), '.', 1) = 'heymail' THEN email
                WHEN split_part(split_part(email,'@', 2), '.', 1) = 'qq' THEN email
                ELSE split_part(split_part(email,'@', 2), '.', 1)
                END as domain,
            CASE
                WHEN split_part(split_part(email,'@', 2), '.', 1) = 'letsdeel' THEN 1
                WHEN split_part(split_part(email,'@', 2), '.', 1) = '' THEN 1
                ELSE 0
                END as remove_flag,
    join_date
    from cohort_revenue
    order by 1 desc, 2 desc, 4
),

-- Bring in contractor and eor counts

contract_counts as (
    select
    t.day,
    CASE
        WHEN split_part(split_part(p.email,'@', 2), '.', 1) = 'gmail' THEN p.email
        WHEN split_part(split_part(p.email,'@', 2), '.', 1) = 'yahoo' THEN p.email
        WHEN split_part(split_part(p.email,'@', 2), '.', 1) = 'letsdeel' THEN p.email
        WHEN split_part(split_part(p.email,'@', 2), '.', 1) = 'aol' THEN p.email
        WHEN split_part(split_part(p.email,'@', 2), '.', 1) = 'googlemail' THEN p.email
        WHEN split_part(split_part(p.email,'@', 2), '.', 1) = 'protonmail' THEN p.email
        WHEN split_part(split_part(p.email,'@', 2), '.', 1) = 'outlook' THEN p.email
        WHEN split_part(split_part(p.email,'@', 2), '.', 1) = 'hotmail' THEN p.email
        WHEN split_part(split_part(p.email,'@', 2), '.', 1) = 'mail' THEN p.email
        WHEN split_part(split_part(p.email,'@', 2), '.', 1) = 'heymail' THEN p.email
        WHEN split_part(split_part(p.email,'@', 2), '.', 1) = 'qq' THEN p.email
        ELSE split_part(split_part(p.email,'@', 2), '.', 1)
        END as domain,
    count(*) as count_total_contracts_active,
    sum(case when contract_type <> 'eor' then 1 else 0 end) as count_non_eor_contracts_active,
    sum(case when contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_active
    from (select distinct date(created_at) as day from rds.transaction) t
    left join rds.contract c on c.created_at <= t.day
        and (c.completed_at >= t.day or c.completed_at is null)
        and c.id > 0
        and c.status in ('in_progress', 'completed', 'processing_payment', 'waiting_for_client_payment')
    left join rds."Teams" te on c.team_id = te.id
    left join rds.profile p on te."ownerId" = p.id
    where c.id > 0
    group by 1,2
),

start_date_series as (
  select
  domain,
  generate_series(start_year_mon, now(), '1 month'::interval) as year_mon
  from (select domain, min(year_mon) as start_year_mon from domain_revenues group by 1) a
),

domain_revenues_with_count as (
    select
    a.year_mon,
    a.domain,
    b.remove_flag,
    coalesce(c.amount_usd_month, 0) as amount_usd_month,
    coalesce(d.count_total_contracts_active, 0) as count_total_contracts_active
    from
    start_date_series a
    left join (select distinct domain, remove_flag from domain_revenues) b on a.domain = b.domain
    left join (select year_mon, domain, sum(amount_usd_month) as amount_usd_month from domain_revenues group by 1,2) c on a.year_mon = c.year_mon and a.domain = c.domain
    left join contract_counts d on (a.year_mon + interval '1 month' - interval '1 day') = d.day and a.domain = d.domain
),

-- Pivot

client_data as (
  select
  a.*,
  b.amount_usd_month as amount_usd_1_month_ago,
  c.amount_usd_month as amount_usd_2_month_ago,
  case when a.amount_usd_month > 0 and (b.amount_usd_month = 0 or b.amount_usd_month is null) and (c.amount_usd_month = 0 or c.amount_usd_month is null) then 'new'::varchar
      when (a.amount_usd_month = 0 or a.amount_usd_month is null)
            and (b.amount_usd_month = 0 or b.amount_usd_month is null)
            and (c.amount_usd_month = 0 or c.amount_usd_month is null)
            --and c.amount_usd_month > 0
            then 'churn'::varchar
      when a.amount_usd_month > coalesce(b.amount_usd_month, 0) then 'upsell'::varchar
      when a.amount_usd_month < coalesce(b.amount_usd_month, 0) then 'downsell'::varchar
      when a.amount_usd_month = coalesce(b.amount_usd_month, 0) then 'no_change'::varchar
      when (a.amount_usd_month = 0 or a.amount_usd_month is null) and (b.amount_usd_month > 0 ) then 'may_churn'::varchar
      else 'not_defined'::varchar end as status
  from domain_revenues_with_count a
  left join domain_revenues_with_count b on a.domain = b.domain and a.year_mon - interval '1' month = b.year_mon
  left join domain_revenues_with_count c on a.domain = c.domain and a.year_mon - interval '2' month = c.year_mon
  where a.remove_flag = 0
  -- QA without remove_flag is exactly total revenue on Finance dashboard
),

client_summary as (
    select
    year_mon,
    sum(coalesce(amount_usd_1_month_ago, 0)) as starting_usd_month,
    sum(case when status = 'new' then amount_usd_month else 0 end)::float as usd_new,
    sum(case when status = 'churn' then (amount_usd_2_month_ago) * -1 else 0 end)::float as usd_churn,
    sum(case when status = 'upsell' then amount_usd_month - amount_usd_1_month_ago else 0 end)::float as usd_upsell,
    sum(case when status = 'downsell' then amount_usd_month - amount_usd_1_month_ago else 0 end)::float as usd_downsell
    from client_data
    group by 1
    order by 1
)

select
year_mon,
((usd_upsell + usd_downsell) / starting_usd_month) * -1 as net_churn
from client_summary
where starting_usd_month > 0
and year_mon >= '2021-01-01';

drop table metabase_precalculations.success_net_mrr_churn;
create table metabase_precalculations.success_net_mrr_churn as select * from metabase_precalculations.success_net_mrr_churn_tmp;
drop table metabase_precalculations.success_net_mrr_churn_tmp;