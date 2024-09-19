-- dim_background_check_retention.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "onboarding",
    tags = ["hourly", "product", "tags"],
    unique_key = 'background_checks_retention_id'
) }}

with fact_background_checks as (
    select *
    from
        {{ ref('fact_background_checks') }}
),

first_month as (
    select
        organization_id,
        min(date_trunc('month', contract_created_at::date)) as first_month
    from
        fact_background_checks
    group by
        organization_id
),

number_orgs as (
    select
        first_month,
        count(distinct organization_id) as number_orgs
    from
        first_month
    group by
        first_month
),

org_months as (
    select distinct
        fact_background_checks.organization_id,
        first_month.first_month,
        datediff('month', first_month.first_month, date_trunc('month', fact_background_checks.contract_created_at::date)) as months
    from
        fact_background_checks
        left join first_month
            on fact_background_checks.organization_id = first_month.organization_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['org_months.first_month', 'org_months.months']) }} as background_checks_retention_id,
        org_months.first_month,
        number_orgs.number_orgs,
        org_months.months,
        count(distinct org_months.organization_id) as month_number_orgs,
        count(distinct org_months.organization_id) / number_orgs.number_orgs as percentage_orgs
    from
        org_months
        inner join number_orgs
            on org_months.first_month = number_orgs.first_month
    group by
        org_months.first_month,
        number_orgs.number_orgs,
        org_months.months
)

select * from final
