--revops_monthly_product_metrics.sql
{{ config(
    materialized = 'table',
    schema = 'revops',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['hourly'],
    enabled = false
  )
}}

with base_revops_monthly_product_metrics as (
    select *
    from {{ ref('base_revops_monthly_product_metrics') }}
    where date_trunc('month', analysed_month) >= '2023-1-1'
),

dim_org as (
    select * from {{ ref('dim_organization') }}
),

final as (
    select distinct
        {{ dbt_utils.generate_surrogate_key(['uc.analysed_month','uc.organization_id', 'uc.revenue_category']) }}
            as revops_monthly_product_metrics_id,
        uc.analysed_month,
        uc.organization_id,
        do.account_id,
        left(do.account_name, 40) as account_name, --limiting the number of characters to 40 due limitations from syncari
        uc.account_owner_id,
        uc.partnership_manager_id,
        uc.revenue_category,
        uc.new_active_contracts,
        uc.total_active_contracts,
        uc.renewing_active_contracts,
        uc.total_payable_contracts,
        uc.total_deposits,
        round(uc.total_revenue_usd, 2) as total_revenue_usd,
        round(uc.new_revenue_usd, 2) as new_revenue_usd,
        round(uc.total_revenue_usd - uc.new_revenue_usd, 2) as renewing_revenue,
        round(uc.last_month_mrr, 2) as last_month_mrr,
        round(uc.two_month_mrr, 2) as two_month_mrr,
        case
            when uc.last_month_mrr = 0 or uc.two_month_mrr = 0 then 0
            else round(div0null(uc.last_month_mrr, uc.two_month_mrr) - 1, 2)
        end as mrr_mom_change,
        round(uc.mtd_mrr, 2) as mtd_mrr,
        round(uc.yearly_revenue, 2) as yearly_revenue,
        concat(uc.revenue_category, '_', do.account_id) as parent_external_id,
        concat(to_char(uc.analysed_month, 'YYYY-MM'), '_', uc.revenue_category, '_', do.account_id) as child_external_id
    from
        base_revops_monthly_product_metrics as uc
        left join dim_org as do
            on uc.organization_id = do.organization_id

    where uc.organization_id is not null
)

select * from final
