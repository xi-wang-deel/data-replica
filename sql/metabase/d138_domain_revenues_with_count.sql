create table metabase_precalculations.d138_domain_revenues_with_count_tmp as
with start_date_series as (
  select
  domain,
  generate_series(start_year_mon, now(), '1 month'::interval) as year_mon
  from (select domain, min(year_mon) as start_year_mon from metabase_precalculations.d138_domain_revenues group by 1) a
)
select
    a.year_mon,
    a.domain,
    COALESCE(CSMx.account_owner_name,'No_CSM_matched') as CSM,
    b.remove_flag,
    coalesce(c.amount_usd_month, 0) as amount_usd_month,
    coalesce(d.count_total_contracts_active, 0) as count_total_contracts_active
    from
    start_date_series a
    left join (select distinct domain, remove_flag from metabase_precalculations.d138_domain_revenues) b on a.domain = b.domain
    left join (select year_mon, domain, sum(amount_usd_month) as amount_usd_month from metabase_precalculations.d138_domain_revenues group by 1,2) c on a.year_mon = c.year_mon and a.domain = c.domain
    left join metabase_precalculations.d138_contract_counts d on (a.year_mon + interval '1 month' - interval '1 day') = d.day and a.domain = d.domain
    LEFT JOIN metabase_precalculations.d138_csms CSMx ON CSMx.domain = a.domain
    LEFT JOIN analytics.csms ON analytics.csms.csm = CSMx.account_owner_name;

drop table if exists metabase_precalculations.d138_domain_revenues_with_count;
create table metabase_precalculations.d138_domain_revenues_with_count as select * from metabase_precalculations.d138_domain_revenues_with_count_tmp;
drop table metabase_precalculations.d138_domain_revenues_with_count_tmp;