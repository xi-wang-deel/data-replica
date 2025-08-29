-- fact_deel_it_monthly_service_uptake_cohorts

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily']
) }}

with organization_cohorts as (
    -- Get the first date each organization was marked as active (cohort date)
    select
        organization_id,
        date_trunc('month',min(date_day)) as cohort_month
    from {{ ref('int_deel_it_organization_status_by_day') }}
    where status = 'active'
    group by organization_id
),

monthly_spine as (
    -- Create monthly spine for all organizations
    select
        date_trunc('month', date_day) as date_month,
        organization_id
    from {{ ref('int_deel_it_organization_status_by_day') }}
    where status = 'active'
    group by all
),

cohort_analysis as (
    -- Add cohort information and calculate months since cohort
    select
        ms.date_month,
        ms.organization_id,
        oc.cohort_month,
         datediff('month', oc.cohort_month, ms.date_month)  as months_since_cohort
    from monthly_spine as ms
        inner join organization_cohorts as oc
            on ms.organization_id = oc.organization_id
    where ms.date_month >= oc.cohort_month
),

invoice_entries as (
    select
        id,
        organization_id,
        invoice_date,
        service_category
    from {{ ref('int_deel_it_invoice_entries') }}
    where
        invoice_date is not null
        and organization_id is not null
        and service_category is not null
),

organization_service_uptake as (
    -- Calculate service uptake for each organization per month
    select
        ca.date_month,
        ca.organization_id,
        ca.cohort_month,
        ca.months_since_cohort,
        -- Current month services (only for the specific month)
        count(distinct case
            when
                ie.invoice_date >= ca.date_month
                and ie.invoice_date < dateadd('month', 1, ca.date_month)
                then ie.service_category
        end) as count_services_used_current_month
    from cohort_analysis as ca
        left join invoice_entries as ie
            on ca.organization_id = ie.organization_id
    group by all
),

monthly_metrics as (
    -- Aggregate to monthly level with cohort analysis
    select
        date_month,
        cohort_month,
        count(distinct organization_id) as total_active_organizations,
        sum(count_services_used_current_month) as total_services_used_current_month,
        avg(count_services_used_current_month) as avg_services_per_org_current_month
    from organization_service_uptake
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date_month', 'cohort_month']) }} as unique_key,
        date_month,
        cohort_month,

        -- Metrics
        total_active_organizations,
        total_services_used_current_month,
        avg_services_per_org_current_month,

        -- Cohort analysis helpers
        datediff('month', cohort_month, date_month) as months_since_cohort_start

    from monthly_metrics
)

select * from final
