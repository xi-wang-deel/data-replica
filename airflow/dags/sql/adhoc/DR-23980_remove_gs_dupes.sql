delete from transformation.export_gainsight.export__gainsight_events_snapshot
where unique_key in (
    select unique_key from (
        select
            unique_key,
            count(*)
        from transformation.export_gainsight.export__gainsight_events_snapshot
        where dbt_valid_to is null
        and unique_key is not null
        group by unique_key
        having count(*) > 1
    )
)