create table metabase_precalculations.d138_contract_counts_tmp as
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
    group by 1,2;

drop table if exists metabase_precalculations.d138_contract_counts;
create table metabase_precalculations.d138_contract_counts as select * from metabase_precalculations.d138_contract_counts_tmp;
drop table metabase_precalculations.d138_contract_counts_tmp;