delete from transformation.stg_api.stg_api__raw_datadog_logs
where request_id in (
    select old.request_id
    from transformation.stg_api.stg_api__raw_datadog_logs as old
    inner join transformation.stg_api.stg_api__datadog_logs_v2 as new
    on old.request_id = new.request_id
);