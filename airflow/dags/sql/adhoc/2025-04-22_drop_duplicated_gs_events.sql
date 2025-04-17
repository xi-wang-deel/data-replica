delete from TRANSFORMATION.export_gainsight.export__gainsight_events_snapshot
where unique_key in (
    select unique_key from (
        select
            unique_key,
            row_number() over (partition by unique_key order by dbt_updated_at desc) as row_num
        from transformation.export_gainsight.export__gainsight_events_snapshot
        where dbt_valid_to is null
    )
    where row_num > 1 )
and dbt_valid_to is null