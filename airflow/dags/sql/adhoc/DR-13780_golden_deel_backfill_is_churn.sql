update transformation.dbt_product.int_golden_deel_history as gdh
set is_organization_churned = IS_ORGANIZATION_CHURNED_V2
from (
with churned as (
    select
        organization_id,
        max_churn_month
    from
        analytics.dbt_postgres_rds.dim_organization
    where is_churn = true
),

not_churned as (
    select
        organization_id, null
    from
        analytics.dbt_postgres_rds.dim_organization
    where is_churn = false or is_churn is null
),

all_orgs as (
    select *
    from
        churned
    union all
    select *
    from
        not_churned
),

to_backfill as (
    select
        date_trunc('day', golden_deel_history.observed_at) as observed_at_day,
        golden_deel_history.organization_id,
        golden_deel_history.is_organization_churned,
        case
            when observed_at >= '2024-02-07' then coalesce(golden_deel_history.is_organization_churned, false)
            when observed_at < '2024-02-07' and observed_at > max_churn_month then true
            else false
        end as is_organization_churned_v2
    from
        analytics.dbt_product.golden_deel_history
            left join all_orgs
            on all_orgs.organization_id = golden_deel_history.organization_id
    where observed_at < '2024-02-07'
)

select
    observed_at_day,
    organization_id,
    is_organization_churned_v2
from to_backfill
) as final
where final.organization_id = gdh.organization_id and date_trunc('day', gdh.observed_at) = final.observed_at_day
and date_trunc('day', observed_at) < '2024-02-07';