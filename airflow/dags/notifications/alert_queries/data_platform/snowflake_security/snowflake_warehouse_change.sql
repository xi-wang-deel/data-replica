-- show warehouses;
with current_wh_state as (
    select
     *
    from raw.security_monitoring.warehouse_archive
),
prev_wh_state as (
    select
     *
    from raw.security_monitoring.t_warehouse_archive
    where run_timestamp < (select max(run_timestamp) from current_wh_state)
    qualify row_number() over (partition by name order by run_timestamp desc) = 1
),

state_change_summary as ( 
select
        a.name as wh_name, 
        a.size as current_size, 
        a.type as current_type,
        a.min_cluster_count as current_min_cluster_count,
        a.max_cluster_count as current_max_cluster_count,
        a.enable_query_acceleration as current_enable_query_acceleration,
        a.query_acceleration_max_scale_factor as current_query_acceleration_max_scale_factor,
        b.size as prev_size, 
        b.type as prev_type,
        b.min_cluster_count as prev_min_cluster_count,
        b.max_cluster_count as prev_max_cluster_count,
        b.enable_query_acceleration as prev_enable_query_acceleration,
        b.query_acceleration_max_scale_factor as prev_query_acceleration_max_scale_factor,
    from current_wh_state a 
    join prev_wh_state b on 
    a.name = b.name
    where 
    coalesce(a.size, '') <> coalesce(b.size, '') or 
    coalesce(a.type, '') <> coalesce(b.type, '') or 
    coalesce(a.min_cluster_count, '') <> coalesce(b.min_cluster_count, '') or 
    coalesce(a.max_cluster_count, '') <> coalesce(b.max_cluster_count, '') or 
    coalesce(a.enable_query_acceleration, '') <> coalesce(b.enable_query_acceleration, '') or 
    coalesce(a.query_acceleration_max_scale_factor, '') <> coalesce(b.query_acceleration_max_scale_factor, '')
    ),

state_change_summary_one_row as (
    select
      listagg('
      • '|| coalesce(wh_name,'')) as summary_message
    from state_change_summary
)
select
    listagg('Following Warehouse state changed yesterday:'|| coalesce(summary_message,'')) as message
from state_change_summary_one_row
where NULLIF(summary_message, '') is not null
group by summary_message