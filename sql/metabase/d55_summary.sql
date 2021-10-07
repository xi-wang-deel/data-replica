create table metabase_precalculations.d55_summary_tmp as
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
    --and type <> 'transferwiseFeeRealBatch'
    and a.type in ('eorRevenues', 'saasFees', 'serviceFees');

drop table if exists metabase_precalculations.d55_summary;
create table metabase_precalculations.d55_summary as select * from metabase_precalculations.d55_summary_tmp;
drop table metabase_precalculations.d55_summary_tmp;