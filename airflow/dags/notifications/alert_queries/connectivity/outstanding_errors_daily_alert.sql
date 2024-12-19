with gp_outstanding_errors as (

    select count(*) as gp_errors_count
    from analytics.connectivity.fact_integration_syncs_daily
    where
        integration_segment = 'gp'
        and is_outstanding = true
        and sync_created_at::date = current_date - 2

),

accounting_outstanding_errors as (

    select count(*) as accounting_errors_count
    from analytics.connectivity.fact_integration_syncs_daily
    where
        integration_segment = 'accounting'
        and is_outstanding = true
        and sync_created_at::date = current_date - 2

)

select
    'Date: ' || (current_date - 2)::string
    || ' | GP outstanding errors: ' || coalesce(gp_errors_count, 0)
    || ' | Accounting outstanding errors: '
    || coalesce(accounting_errors_count, 0) as message
from gp_outstanding_errors, accounting_outstanding_errors
