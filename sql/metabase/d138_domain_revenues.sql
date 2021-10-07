create table metabase_precalculations.d138_domain_revenues_tmp as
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
    from metabase_precalculations.d138_cohort_revenue
    order by 1 desc, 2 desc, 4;

drop table if exists metabase_precalculations.d138_domain_revenues;
create table metabase_precalculations.d138_domain_revenues as select * from metabase_precalculations.d138_domain_revenues_tmp;
drop table metabase_precalculations.d138_domain_revenues_tmp;