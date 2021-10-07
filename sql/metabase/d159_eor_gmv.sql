create table metabase_precalculations.d159_eor_gmv_tmp as
select
        DATE_TRUNC('month', i.created_at)::DATE AS month_gmv,
        i.user_id as client_id,
        sum(i.amount / (i.rates::json -> 'rates' ->> i.currency)::float) as eor_gmv_amount
    from rds.invoice i
    where
        status='paid'
        and i.contract_id in (select id from rds.contract where contract_type = 'eor' and status in ('in_progress', 'completed'))
    group by 1,2;

drop table if exists metabase_precalculations.d159_eor_gmv;
create table metabase_precalculations.d159_eor_gmv as select * from metabase_precalculations.d159_eor_gmv_tmp;
drop table metabase_precalculations.d159_eor_gmv_tmp;