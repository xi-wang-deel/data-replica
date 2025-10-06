delete from transformation.export_gainsight.export__gainsight_organizations_snapshot
where dbt_valid_to is null and organization_id in (
    select distinct organization_id
    from (
        select
            organization_id,
            count(*) as num_rows
        from transformation.export_gainsight.export__gainsight_organizations_snapshot
        where dbt_valid_to is null
        group by 1
    )
    where num_rows = 2 and dbt_valid_to is null
);
