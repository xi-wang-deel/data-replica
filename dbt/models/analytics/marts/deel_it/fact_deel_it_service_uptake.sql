-- fact_deel_it_service_uptake.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily']
) }}

with spine as (
    /* Monthly spine for active organizations */
    select
        date_trunc('month', date_day) as date_month,
        dateadd('month', -12, date_month) as date_month_minus_12_month,
        organization_id
    from {{ ref('int_deel_it_organization_status_by_day') }}
    where status = 'active'
    group by all
),

invoice_entries as (
    /* Invoice entries for service usage tracking */
    select
        id,
        organization_id,
        invoice_date,
        service_category
    from {{ ref('int_deel_it_invoice_entries') }}

),

organization_service_uptake as (
    /* Calculate 12-month rolling service usage per organization */
    select
        spine.date_month,
        spine.organization_id,
        count(distinct invoice_entries.service_category) as count_services_used_12m
    from spine
        left join invoice_entries
            on spine.organization_id = invoice_entries.organization_id
            and invoice_entries.invoice_date >= spine.date_month_minus_12_month
            and invoice_entries.invoice_date < spine.date_month
    group by all
),

service_uptake as (
    /* Calculate average service uptake across all organizations */
    select
        date_month,
        avg(count_services_used_12m) as avg_service_uptake
    from organization_service_uptake
    group by date_month
),

final as (
    select
        -- ids
        {{ dbt_utils.generate_surrogate_key(['date_month']) }} as unique_key,
        
        -- strings
        -- (none in this model)
        
        -- numerics
        avg_service_uptake,
        
        -- booleans
        -- (none in this model)
        
        -- dates
        date_month
        
        -- timestamps
        -- (none in this model)
        
        -- semi-structured data
        -- (none in this model)
    from service_uptake
)

select * from final