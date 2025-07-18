-- fact_retention_ic_contracts_monthly

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['hourly']
) }}

with final as (
    select
        retention.unique_key,
        retention.reporting_month,
        retention.contract_id,
        retention.organization_id,
        retention.primary_product_code,
        retention.business_unit,
        retention.contract_retention_status,
        retention.is_retained_start_of_month,
        retention.is_retained_end_of_month,
        boolor_agg(activity.is_active_on_date) as is_active_on_month,
        retention.first_retained_date_in_month,
        retention.last_retained_date_in_month,
        count(distinct all_invoices.invoice_id) as number_of_all_invoices_on_month,
        count(distinct paid_invoices.invoice_id) as number_of_paid_invoices_on_month,
        retention.new_date,
        retention.churn_date,
        retention.return_date
    from {{ ref('int_retention_core_contracts_monthly') }} as retention
        left join {{ ref('int_child_invoices') }} as paid_invoices
            on
                retention.contract_id = paid_invoices.contract_id
                and retention.reporting_month = date_trunc('month', coalesce(paid_invoices.processed_at, '9999-01-01'))
        left join {{ ref('int_child_invoices') }} as all_invoices
            on
                retention.contract_id = all_invoices.contract_id
                and retention.reporting_month = date_trunc('month', coalesce(all_invoices.issued_at, '9999-01-01'))
        left join {{ ref('int_contract_activity_daily') }} as activity
            on
                retention.contract_id = activity.contract_id
                and retention.reporting_month = date_trunc('month', activity.date)
    where retention.primary_product_code in ('ic', 'cor')
    group by all
)

select *
from final
