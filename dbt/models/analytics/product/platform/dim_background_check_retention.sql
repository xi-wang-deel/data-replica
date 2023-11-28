
{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"],
    unique_key = 'background_checks_retention_id'
) }}

with first_month as (
    select
        organization_id,
        min(date_trunc('month', contract_created_at::date)) as first_month
    from
        {{ ref('fact_background_checks') }}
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
        bc.organization_id,
        fm.first_month,
        datediff('month', fm.first_month, date_trunc('month', bc.contract_created_at::date)) as months
    from
        {{ ref('fact_background_checks') }} as bc
        left join first_month as fm
            on bc.organization_id = fm.organization_id
),

retention_matrix_background_checks as (
    select
        om.first_month,
        nor.number_orgs,
        om.months,
        count(distinct om.organization_id) as month_number_orgs,
        count(distinct om.organization_id) / nor.number_orgs as percentage_orgs
    from
        org_months as om
        join number_orgs as nor
            on om.first_month = nor.first_month
    group by
        om.first_month,
        nor.number_orgs,
        om.months
)

select
    {{ dbt_utils.generate_surrogate_key(['first_month', 'months']) }} as background_checks_retention_id,
    *
from
    retention_matrix_background_checks