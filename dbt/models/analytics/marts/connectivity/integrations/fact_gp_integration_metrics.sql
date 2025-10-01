-- fact_gp_integration_metrics.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}


with active_orgs_monthly as (

    select distinct
        organization_id,
        reporting_month as activity_month
    from {{ ref('int_organization_contracts_monthly') }}
    where
        contracts_active_monthly > 0
        and (organization_id is not null and organization_id != 'no_organization_attributed')

),

-- orgs that activated a GP integration
gp_integration as (

    select
        organization_id,
        listagg(distinct integration_name, ', ') within group (order by integration_name) as integration_names,
        true as has_gp_integration_activated,
        min(integration_activated_at) as first_integration_activated_at,
        max(integration_deleted_at) as last_integration_deactivated_at,
        -- this approximates the start and end of using GP integrations, but if there are gaps in between, they are ignored for simplier logic.
        max(integration_activated_at) < max(coalesce(integration_deleted_at, '1900-01-01')) as is_last_gp_integration_deactivated
        -- true if the last activation is before the last deletion, meaning the last integration is currently deactivated
    from {{ ref('fact_integrations') }}
    where
        integration_category = 'hris'
        and integration_built_by = 'deel'
        and is_gp_synced = true
    group by 1

),

gp_gmv as (

    select
        reporting_month as gmv_month,
        organization_id,
        sum(coalesce(gmv_paid_amount_usd_by_issue_date, 0) + coalesce(gmv_processing_amount_usd_by_issue_date, 0)) as gmv_usd
    from {{ ref('int_organization_gmv_monthly') }}
    where
        primary_product_code = 'gp'
        and organization_id != 'no_organization_attributed'
        and (gmv_paid_amount_usd_by_issue_date is not null or gmv_processing_amount_usd_by_issue_date is not null)
    group by 1, 2

),

gp_revenue as (

    select
        organization_id::string as organization_id,
        date_trunc('month', revenue_date) as revenue_month,
        sum(revenue_in_usd) as revenue_usd
    from {{ ref('fact_revenues') }}
    where
        organization_id is not null
        and revenue_category = 'Global payroll'
        and business_unit = 'Payroll'
    group by 1, 2

),

-- combining GP revenue and GMV
combined as (

    select
        coalesce(gp_revenue.organization_id, gp_gmv.organization_id) as organization_id,
        coalesce(gp_revenue.revenue_month, gp_gmv.gmv_month) as activity_month,
        coalesce(gp_revenue.revenue_usd, 0) as revenue_usd,
        coalesce(gp_gmv.gmv_usd, 0) as gmv_usd
    from gp_revenue
        full join gp_gmv
            on
                gp_revenue.organization_id = gp_gmv.organization_id
                and gp_revenue.revenue_month = gp_gmv.gmv_month

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['combined.organization_id', 'combined.activity_month']) }} as pk,
        combined.organization_id,
        combined.activity_month,
        combined.revenue_usd,
        combined.gmv_usd,
        gp_integration.integration_names,
        coalesce(gp_integration.has_gp_integration_activated, false) as has_gp_integration_activated,
        coalesce(gp_integration.is_last_gp_integration_deactivated, false) as is_last_gp_integration_deactivated,
        gp_integration.first_integration_activated_at,
        gp_integration.last_integration_deactivated_at

    from combined
        inner join active_orgs_monthly /* to get orgs with active contract only,
                                          14 rows don't have an active contract in a given month */
            on
                combined.organization_id = active_orgs_monthly.organization_id
                and combined.activity_month = active_orgs_monthly.activity_month
        left join gp_integration
            on combined.organization_id = gp_integration.organization_id

)

select *
from final
