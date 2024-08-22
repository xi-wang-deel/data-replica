with admin_queries as ( -- get dag stats for last completed week
    select user_name,
           role_name,
           count(1) as query_count
    from raw.security_monitoring.admin_account_usage_query_history_archive
    where start_time::date = current_date - 1
      and upper(user_name) not in ('ADAPTIVE_MONITOR')
      and role_name not in ('USERADMIN')
    group by all
    order by 1, 2),

     usage_summary as ( -- create messaging
         select role_name || ' Used by ' || listagg(user_name || ' (' || query_count || ') ', '| ')
                    as message
         from admin_queries
         group by role_name),

     usage_summary_one_row as (select listagg('
      • ' || coalesce(message, '')) as summary_message
                               from usage_summary)
select listagg('Yesterday, following people used high end roles on ' || try_to_date(current_date - 1) || ': ' ||
               coalesce(summary_message, '')) as message
from usage_summary_one_row
where nullif(trim(summary_message), '') is not null
group by summary_message