--revops_monthly_product_metrics.sql
{{ config(
    materialized = 'table',
    schema = 'revops',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['hourly']
  )
}}

with int_revops_monthly_product_metrics as (
    select *
    from {{ ref('int_revops_monthly_product_metrics') }}
    where
        date_trunc('year', analysed_month) < date_trunc('year', current_date())
        and month(analysed_month) = 12

    union all

    select *
    from {{ ref('int_revops_monthly_product_metrics') }}
    where
        date_trunc('month', analysed_month) > date_trunc('month', current_date()) - interval '12 months'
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
        do.account_name,
        uc.account_owner_id,
        uc.partnership_manager_id,
        uc.revenue_category,
        uc.new_active_contracts,
        uc.total_active_contracts,
        uc.renewing_active_contracts,
        uc.total_payable_contracts,
        uc.total_deposits,
        uc.total_revenue_usd,
        uc.new_revenue_usd,
        round(uc.total_revenue_usd - uc.new_revenue_usd, 2) as renewing_revenue,
        uc.last_month_mrr,
        uc.two_month_mrr,
        case
            when uc.last_month_mrr = 0 or uc.two_month_mrr = 0 then 0
            else round(div0null(uc.last_month_mrr, uc.two_month_mrr) - 1, 2)
        end as mrr_mom_change,
        uc.mtd_mrr,
        uc.yearly_revenue,
        concat(uc.revenue_category, '_', do.account_id) as parent_external_id,
        concat(to_char(uc.analysed_month, 'YYYY-MM'), '_', uc.revenue_category, '_', do.account_id) as child_external_id
    from
        int_revops_monthly_product_metrics as uc
        left join dim_org as do
            on uc.organization_id = do.organization_id

    where uc.organization_id is not null
)

select * from final
