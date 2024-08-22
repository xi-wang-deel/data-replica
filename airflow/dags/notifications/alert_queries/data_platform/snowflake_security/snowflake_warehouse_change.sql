-- show warehouses;
with current_wh_state as (select *
                          from raw.security_monitoring.warehouse_archive),
     config_wh_state as (select *
                         from raw.security_monitoring.account_warehouse_configurations),

     state_change_summary as (select a.name                                as wh_name,
                                     a.size                                as current_size,
                                     a.type                                as current_type,
                                     a.min_cluster_count                   as current_min_cluster_count,
                                     a.max_cluster_count                   as current_max_cluster_count,
                                     a.enable_query_acceleration           as current_enable_query_acceleration,
                                     a.query_acceleration_max_scale_factor as current_query_acceleration_max_scale_factor,
                                     b.size                                as prev_size,
                                     b.type                                as prev_type,
                                     b.min_cluster_count                   as prev_min_cluster_count,
                                     b.max_cluster_count                   as prev_max_cluster_count,
                                     b.enable_query_acceleration           as prev_enable_query_acceleration,
                                     b.query_acceleration_max_scale_factor as prev_query_acceleration_max_scale_factor,
                              from current_wh_state a
                                       join config_wh_state b on
                                  a.name = b.name
                              where coalesce(a.size, '') <> coalesce(b.size, '')
                                 or coalesce(a.type, '') <> coalesce(b.type, '')
                                 or coalesce(a.min_cluster_count, '') <> coalesce(b.min_cluster_count, '')
                                 or coalesce(a.max_cluster_count, '') <> coalesce(b.max_cluster_count, '')
                                 or
                                  coalesce(a.enable_query_acceleration, '') <> coalesce(b.enable_query_acceleration, '')
                                 or coalesce(a.query_acceleration_max_scale_factor, '') <>
                                    coalesce(b.query_acceleration_max_scale_factor, '')),

     state_change_summary_one_row as (select listagg('
      • ' || coalesce(wh_name, '')) as summary_message
                                      from state_change_summary),
     alter_wh_queries as (select user_name,
                                 count(1) as query_count
                          from raw.security_monitoring.t_account_usage_query_history_archive
                          where (start_time::date = current_date - 1 or end_time::date = current_date - 1)
                            and query_text ilike '%alter warehouse%'
                            and lower(query_type) not in ('select')
                          group by user_name),
     summary_alter_wh_queries
         as (select listagg(coalesce(user_name, '') || ' (' || query_count || ') ') as summary_message
             from alter_wh_queries),
     final_summary
         as (select listagg('Following Warehouse state changed on ' || try_to_date(current_date - 1) || ': ' ||
                            nullif(summary_message, '')) as message
             from state_change_summary_one_row
             where nullif(summary_message, '') is not null
             group by summary_message
             union all
             select listagg('Following Users used ALTER WAREHOUSE queries on ' || try_to_date(current_date - 1) ||
                            ': ' || nullif(summary_message, '')) as message
             from summary_alter_wh_queries
             where nullif(summary_message, '') is not null
             group by summary_message),
     final_summary_message as
         (select listagg(nullif(message, '')) as message
          from final_summary
          where nullif(message, '') is not null)
select *
from final_summary_message
where nullif(trim(message), '') is not null