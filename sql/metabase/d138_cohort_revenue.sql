create table metabase_precalculations.d138_cohort_revenue_tmp as
select
    to_date(cast(date(("transactionAt")) as TEXT),'YYYY-MM-01') as year_mon,
    s.team_id,
    coalesce(town.email, p.email) as email,
    coalesce(town.created_at, p.created_at) as join_date,
    sum(s.amount) as total_revenue_usd
    from metabase_precalculations.d138_summary s
    left join team_owners town on s.team_id = town.team_id
    left join rds.profile p on s."userId" = p.id
    group by 1,2,3,4
    order by 1 desc;

drop table if exists metabase_precalculations.d138_cohort_revenue;
create table metabase_precalculations.d138_cohort_revenue as select * from metabase_precalculations.d138_cohort_revenue_tmp;
drop table metabase_precalculations.d138_cohort_revenue_tmp;