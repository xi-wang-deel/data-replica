create table metabase_precalculations.d138_team_owners_tmp as
    select distinct
    t."createdAt" as created_at,
    p.email,
    p.id,
    t.id as team_id,
    t.name
    from rds."Teams" t
    left join rds.profile p on t."ownerId" = p.id;

drop table if exists metabase_precalculations.d138_team_owners;
create table metabase_precalculations.d138_team_owners as select * from metabase_precalculations.d138_team_owners_tmp;
drop table metabase_precalculations.d138_team_owners_tmp;