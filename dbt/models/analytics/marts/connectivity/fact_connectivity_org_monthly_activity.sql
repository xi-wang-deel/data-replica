-- fact_connectivity_org_monthly_activity.sql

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

revenue_monthly as (
    select
        reporting_month as revenue_month,
        organization_id,
        sum(revenue_usd) as revenue_usd
    from {{ ref('int_organization_revenue_monthly') }}
    where
        revenue_usd is not null
        and organization_id != 'no_organization_attributed'
    group by 1, 2

),

gmv_monthly as (

    select
        reporting_month as gmv_month,
        organization_id,
        /* processed + paid GMV are taken */
        sum(coalesce(gmv_paid_amount_usd_by_issue_date, 0) + coalesce(gmv_processing_amount_usd_by_issue_date, 0)) as gmv_usd
    from {{ ref('int_organization_gmv_monthly') }}
    where
        organization_id != 'no_organization_attributed'
        and (gmv_paid_amount_usd_by_issue_date is not null or gmv_processing_amount_usd_by_issue_date is not null)
    group by 1, 2

),

api_gmv_monthly as (

    select
        date_trunc('month', processed_at) as gmv_month,
        organization_id,
        sum(gmv_amount_usd) as api_gmv_usd
    from {{ ref('fact_api_gmv') }}
    group by 1, 2

),

gp_integration_gmv_monthly as (

    select
        activity_month as gmv_month,
        organization_id,
        gmv_usd as gp_integration_gmv_usd
    from {{ ref('fact_gp_integration_metrics') }}
    where has_gp_integration_activated = true

),

api_activity as (

    select distinct
        organization_id,
        activity_month::date as activity_month,
        'api' as product_name_agg,
        'api' as product_category_agg,
        'Deel API' as product_segment_agg,
        true as has_active_api
    from {{ ref('fact_api_org_monthly_activity') }}
    where
        has_active_api_usage = true
        and request_type in ('direct', 'indirect')

),

integrations as (

    select
        organization_id,
        activity_month,
        integration_built_by,
        integration_category as product_category,
        integration_name as product_name,
        iff(integration_built_by = 'deel', 'Deel-built integration', 'Partner-built integration') as product_segment
    from {{ ref('fact_integration_monthly_activity') }}
    where is_active = true

),

integration_activity as (

    select
        organization_id,
        activity_month,
        listagg(distinct product_name, ', ') within group (order by product_name) as product_name_agg,
        listagg(distinct product_category, ', ') within group (order by product_category) as product_category_agg,
        listagg(distinct product_segment, ', ') within group (order by product_segment) as product_segment_agg
    from integrations
    group by 1, 2

),

connectivity_activity as (

    select
        coalesce(integration_activity.organization_id, api_activity.organization_id) as organization_id,
        coalesce(integration_activity.activity_month, api_activity.activity_month) as activity_month,

        -- strings concatenated
        coalesce(
            integration_activity.product_name_agg || ', ' || api_activity.product_name_agg,
            integration_activity.product_name_agg,
            api_activity.product_name_agg
        ) as product_name,
        coalesce(
            integration_activity.product_category_agg || ', ' || api_activity.product_category_agg,
            integration_activity.product_category_agg,
            api_activity.product_category_agg
        ) as product_category,
        coalesce(
            integration_activity.product_segment_agg || ', ' || api_activity.product_segment_agg,
            integration_activity.product_segment_agg,
            api_activity.product_segment_agg
        ) as product_segment,

        coalesce(api_activity.has_active_api, false) as has_active_api_usage,
        iff(contains(product_segment, 'Deel-built integration'), true, false) as has_active_deel_integration,
        iff(contains(product_segment, 'Partner-built integration'), true, false) as has_active_partner_integration,

        array_size(strtok_to_array(product_name, ',')) as number_of_products_used

    from integration_activity
        full join api_activity
            on
                integration_activity.organization_id = api_activity.organization_id
                and integration_activity.activity_month = api_activity.activity_month

),

first_invoice as ( -- org start proxy (first invoice due)

    select
        organization_id,
        first_due_date as org_first_invoice_due_date,
        date_trunc('month', first_due_date) as org_first_invoice_due_month
    from {{ ref('base_organization') }}
    where
        first_due_date is not null
        and first_due_date <= current_date

),

accounting_adoption as ( -- org has ≥1 activated accounting integration (ever)

    select
        organization_id,
        max(iff(is_activated, 1, 0)) = 1 as has_activated_accounting_integration
    from {{ ref('fact_integrations') }}
    where integration_category = 'accounting'
    group by 1

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['active_orgs_monthly.activity_month', 'active_orgs_monthly.organization_id']) }} as pk,
        active_orgs_monthly.organization_id,
        active_orgs_monthly.activity_month,
        connectivity_activity.product_name,
        connectivity_activity.product_category,
        connectivity_activity.product_segment,
        connectivity_activity.number_of_products_used,
        coalesce(revenue_monthly.revenue_usd, 0) as revenue_usd,
        coalesce(gmv_monthly.gmv_usd, 0) as gmv_usd,
        coalesce(api_gmv_monthly.api_gmv_usd, 0) as api_gmv_usd,
        coalesce(gp_integration_gmv_monthly.gp_integration_gmv_usd, 0) as gp_integration_gmv_usd,
        iff(connectivity_activity.organization_id is not null and connectivity_activity.activity_month is not null, true, false)
            as has_active_connectivity_usage,
        connectivity_activity.has_active_api_usage,
        connectivity_activity.has_active_deel_integration,
        connectivity_activity.has_active_partner_integration,

        -- "new client" flags (month-aligned and rolling 3 months relative to activity month)
        iff(
            first_invoice.org_first_invoice_due_month = active_orgs_monthly.activity_month,
            true, false
        ) as is_new_client_this_month,
        iff(
            first_invoice.org_first_invoice_due_month between
            dateadd(month, -2, active_orgs_monthly.activity_month)
            and active_orgs_monthly.activity_month,
            true, false
        ) as is_new_client_last_3m,

        first_invoice.org_first_invoice_due_month,

        -- org-level adoption flag
        coalesce(accounting_adoption.has_activated_accounting_integration, false) as has_ever_activated_accounting_integration

    from active_orgs_monthly
    -- left joining to get all orgs with active contract as the denominator of adoption metric, and to get revenue/GMV from those orgs
        left join connectivity_activity
            on
                active_orgs_monthly.organization_id = connectivity_activity.organization_id
                and active_orgs_monthly.activity_month = connectivity_activity.activity_month
        left join revenue_monthly
            on
                active_orgs_monthly.organization_id = revenue_monthly.organization_id
                and active_orgs_monthly.activity_month = revenue_monthly.revenue_month
        left join gmv_monthly
            on
                active_orgs_monthly.organization_id = gmv_monthly.organization_id
                and active_orgs_monthly.activity_month = gmv_monthly.gmv_month
        left join api_gmv_monthly
            on
                active_orgs_monthly.organization_id = api_gmv_monthly.organization_id
                and active_orgs_monthly.activity_month = api_gmv_monthly.gmv_month
        left join gp_integration_gmv_monthly
            on
                active_orgs_monthly.organization_id = gp_integration_gmv_monthly.organization_id
                and active_orgs_monthly.activity_month = gp_integration_gmv_monthly.gmv_month
        left join first_invoice
            on active_orgs_monthly.organization_id = first_invoice.organization_id
        left join accounting_adoption
            on active_orgs_monthly.organization_id = accounting_adoption.organization_id

)

select *
from final
