--base_revops_monthly_product_metrics.sql
{{ config(
    materialized = 'view',
    schema = 'sales',
    tags = ['hourly'],
    enabled = false
  )
}}

with account_owners as (
    select
        partition_date,
        partner_ref_code,
        account_id,
        account_owner_id,
        organization_id
    from {{ ref('int_salesforce_accounts_daily') }}
),

partnerships_manager as (
    select
        partition_date,
        partner_ref_code,
        account_created_date,
        account_owner_id as partnership_manager_id
    from {{ ref('int_salesforce_accounts_daily') }}
    where account_type = 'Partner'
    qualify row_number() over (partition by partner_ref_code order by account_created_date) = 1
),

deposits as (
    select
        date_trunc('month', paid_at) as paid_month,
        organization_id,
        count(
            distinct
            case
                when type = 'EOR_DEPOSIT' then invoice_id
            end
        ) as total_eor_deposits,
        count(
            distinct
            case
                when type = 'SHIELD_DEPOSIT' then invoice_id
            end
        ) as total_shield_deposits
    from
        {{ ref('base_invoices') }}
    where
        is_paid
        and issued_at < current_date()
        and type in ('EOR_DEPOSIT', 'SHIELD_DEPOSIT')
    group by 1, 2
),

base_contracts as (
    select
        c.analysed_month,
        c.analysed_year,
        c.organization_id,
        ao.account_owner_id,
        pm.partnership_manager_id,
        --new contracts
        c.new_premium_contracts,
        c.new_eor_contracts,
        c.new_ic_contracts,
        c.new_shield_contracts,
        c.new_gp_contracts,
        --active contracts
        c.active_gp_contracts,
        c.active_eor_contracts,
        c.active_ic_contracts,
        c.active_shield_contracts,
        c.active_premium_contracts,
        --payable contracts
        c.payable_eor_contracts,
        c.payable_ic_contracts,
        c.payable_shield_contracts,
        c.payable_premium_contracts

    from {{ ref('int_revops_monthly_contracts') }} as c
        left join account_owners as ao
            on
                c.organization_id = ao.organization_id
                and c.analysed_month = ao.partition_date
        left join partnerships_manager as pm
            on
                ao.partner_ref_code = pm.partner_ref_code
                and c.analysed_month = pm.partition_date
),

fact_revenues as (
    select * from {{ ref('int_revops_monthly_revenues') }}
),

union_categories as (--joining all products together
    --to have all products where one line will be one month, org and product, we are using union all by revenue category
    --using the respective fields from the respective CTEs we built above
    select
        bc.analysed_month,
        bc.analysed_year,
        bc.organization_id,
        bc.account_owner_id,
        bc.partnership_manager_id,
        fr.revenue_category_aggregation as revenue_category,
        case
            when fr.revenue_category_aggregation = 'EOR' then coalesce(bc.new_eor_contracts, 0)
            when fr.revenue_category_aggregation = 'Shield' then coalesce(bc.new_shield_contracts, 0)
            when fr.revenue_category_aggregation = 'IC' then coalesce(bc.new_ic_contracts, 0)
            when fr.revenue_category_aggregation = 'Deel Premium' then coalesce(bc.new_premium_contracts, 0)
            when fr.revenue_category_aggregation = 'GP Platform Fee' then coalesce(bc.new_gp_contracts, 0)
            else 0
        end as new_active_contracts,
        case
            when fr.revenue_category_aggregation = 'EOR' then coalesce(bc.active_eor_contracts, 0)
            when fr.revenue_category_aggregation = 'Shield' then coalesce(bc.active_shield_contracts, 0)
            when fr.revenue_category_aggregation = 'IC' then coalesce(bc.active_ic_contracts, 0)
            when fr.revenue_category_aggregation = 'Deel Premium' then coalesce(bc.active_premium_contracts, 0)
            when fr.revenue_category_aggregation = 'GP Platform Fee' then coalesce(bc.active_gp_contracts, 0)
            else 0
        end as total_active_contracts,
        total_active_contracts - new_active_contracts as renewing_active_contracts,
        case
            when fr.revenue_category_aggregation = 'EOR' then coalesce(bc.payable_eor_contracts, 0)
            when fr.revenue_category_aggregation = 'Shield' then coalesce(bc.payable_shield_contracts, 0)
            when fr.revenue_category_aggregation = 'IC' then coalesce(bc.payable_ic_contracts, 0)
            when fr.revenue_category_aggregation = 'Deel Premium' then coalesce(bc.payable_premium_contracts, 0)
            else 0
        end as total_payable_contracts,
        case
            when fr.revenue_category_aggregation = 'EOR' then coalesce(d.total_eor_deposits, 0)
            when fr.revenue_category_aggregation = 'Shield' then coalesce(d.total_shield_deposits, 0)
            else 0
        end as total_deposits,
        case
            when fr.revenue_category_aggregation = 'EOR' then coalesce(fr.total_revenue, 0)
            when fr.revenue_category_aggregation = 'IC' then coalesce(fr.total_revenue, 0)
            when fr.revenue_category_aggregation = 'Shield' then coalesce(fr.total_revenue, 0)
            when fr.revenue_category_aggregation = 'Deel Premium' then coalesce(fr.total_revenue, 0)
            when fr.revenue_category_aggregation = 'PEO' then coalesce(fr.total_revenue, 0)
            when fr.revenue_category_aggregation = 'GP Platform Fee' then coalesce(fr.total_revenue, 0)
            else fr.total_revenue
        end as total_revenue_usd,
        coalesce(fr.new_revenue, 0) as new_revenue_usd,
        coalesce(fr.mrr, 0) as mrr,
        coalesce(fr.mtd_mrr, 0) as mtd_mrr,
        coalesce(fr.last_month_mrr, 0) as last_month_mrr,
        coalesce(fr.two_month_mrr, 0) as two_month_mrr,
        coalesce(fr.yearly_revenue, 0) as yearly_revenue

    from
        base_contracts as bc
        left join fact_revenues as fr
            on
                bc.analysed_month = fr.analysed_month
                and bc.organization_id = fr.organization_id
        left join deposits as d
            on
                bc.analysed_month = d.paid_month
                and bc.organization_id = d.organization_id

),

final as (
    select
        uc.analysed_month,
        uc.analysed_year,
        uc.organization_id,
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
        uc.mrr,
        uc.mtd_mrr,
        uc.last_month_mrr,
        uc.two_month_mrr,
        uc.yearly_revenue

    from
        union_categories as uc
    where
        uc.organization_id is not null
        and uc.revenue_category is not null

    union all

    select
        uc.analysed_month,
        uc.analysed_year,
        uc.organization_id,
        uc.account_owner_id,
        uc.partnership_manager_id,
        'All Categories' as revenue_category,
        sum(uc.new_active_contracts) as new_active_contracts,
        sum(uc.total_active_contracts) as total_active_contracts,
        sum(uc.renewing_active_contracts) as renewing_active_contracts,
        sum(uc.total_payable_contracts) as total_payable_contracts,
        sum(uc.total_deposits) as total_deposits,
        sum(uc.total_revenue_usd) as total_revenue_usd,
        sum(uc.new_revenue_usd) as new_revenue_usd,
        round(
            sum(uc.total_revenue_usd)
            - sum(uc.new_revenue_usd), 2
        ) as renewing_revenue,
        sum(uc.mrr) as mrr,
        sum(uc.mtd_mrr) as mtd_mrr,
        sum(uc.last_month_mrr) as last_month_mrr,
        sum(uc.two_month_mrr) as two_month_mrr,
        sum(uc.yearly_revenue) as yearly_revenue

    from
        union_categories as uc

    where
        uc.organization_id is not null
        and uc.revenue_category is not null
    group by 1, 2, 3, 4, 5, 6
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['analysed_month', 'organization_id', 'revenue_category']) }} as unique_key
from final
