--int_revops_monthly_product_metrics.sql
{{ config(
    materialized = 'view',
    schema = 'revops',
    tags = ['hourly']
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

fact_org as (--dimensions and measures of active contracts, payable contracts and revenue from fact_org_activity
    select
        fca.date::date as analysed_month,
        date_trunc('year', fca.date)::date as analysed_year,
        fca.organization_id,
        ao.account_owner_id,
        pm.partnership_manager_id,
        -- payable contracts
        sum(distinct fca.total_eor_contracts_payable) as total_eor_contracts_payable,
        sum(distinct fca.contractor_contracts_payable) as contractor_contracts_payable,
        sum(distinct fca.shield_contracts_payable) as shield_contracts_payable,
        --revenue
        --different than contract, revenue will be splited on on both lines comparing with fact_revenues, so sum() will fix it
        sum(fca.eor_revenue) as eor_revenue,
        sum(fca.contractor_revenue) as contractor_revenue,
        sum(fca.shield_revenue) as shield_revenue,
        sum(fca.premium_revenue) as premium_revenue
    from
        {{ ref('fact_organization_activity') }} as fca
        left join account_owners as ao
            on
                fca.organization_id = ao.organization_id
                and fca.date = ao.partition_date
        left join partnerships_manager as pm
            on
                ao.partner_ref_code = pm.partner_ref_code
                and fca.date = pm.partition_date
    where fca.date < current_date()
    group by 1, 2, 3, 4, 5
),

premium_payables as (
    select
        date_trunc('month', fi.issued_at) as issued_month,
        fi.organization_id,
        count(distinct fi.contract_id) as payable_contracts
    from
        {{ ref('fact_invoices') }} as fi
        left join {{ ref('fact_contracts') }} as c
            on fi.contract_id = c.contract_id
    where
        fi.is_paid
        and fi.issued_at < current_date()
        and c.is_premium = true
    group by 1, 2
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
        {{ ref('fact_invoices') }}
    where
        is_paid
        and issued_at < current_date()
        and type in ('EOR_DEPOSIT', 'SHIELD_DEPOSIT')
    group by 1, 2
),

fact_client_premium as (--on fact_org_activity, we don't have contract info for premium and new active contracts, so we are bringing from fact_client_act
    select
        date_trunc('month', fca.day)::date as analysed_month,
        fca.organization_id,
        sum(fca.count_active_premium_contracts) as active_premium_contracts,
        sum(pp.payable_contracts) as payable_premium_contracts,
        sum(d.total_eor_deposits) as total_eor_deposits,
        sum(d.total_shield_deposits) as total_shield_deposits,
        sum(fca.count_active_premium_contracts_new) as new_premium_contracts,
        sum(fca.count_eor_contracts_active_new) as new_eor_contracts,
        sum(fca.count_contractor_contracts_active_new) as new_ic_contracts,
        sum(fca.count_active_shielded_contracts_new) as new_shield_contracts,
        sum(fca.count_eor_contracts_active) as total_eor_contracts_active,
        sum(fca.count_contractor_contracts_active) as contractor_contracts_active,
        sum(fca.count_active_shielded_contracts) as shield_contracts_active
    from
        {{ ref('fact_client_activity') }} as fca
        left join premium_payables as pp
            on
                pp.issued_month = date_trunc('month', fca.day)
                and fca.organization_id = pp.organization_id
        left join deposits as d
            on
                d.paid_month = date_trunc('month', fca.day)
                and fca.organization_id = d.organization_id
    where
        (
            fca.is_month_last_day_or_now = 1
            or fca.is_month_last_day_or_now = 0
            and fca.day = current_date() - 1
        )
        and fca.day < current_date()
    group by 1, 2
),

fact_revenues as (
    select
        date_trunc('month', r.revenue_date) as analysed_month,
        date_trunc('year', r.revenue_date) as analysed_year,
        r.organization_id,
        case
            when rs.revenue_category = 'EOR' then 'EOR'
            when rs.revenue_category = 'Contractor fees' then 'IC'
            when rs.revenue_category = 'Deel shield' then 'Shield'
            when rs.revenue_category = 'Premium' then 'Deel Premium'
            else rs.revenue_category
        end as revenue_category_aggregation,
        count(distinct r.contract_id) as count_contracts,
        sum(case
            when r.is_new_contract = true then r.revenue_in_usd
            else 0
        end) as new_revenue,
        sum(case
            when rs.is_mrr = true then r.revenue_in_usd
            else 0
        end) as mrr,
        sum(r.revenue_in_usd) as total_revenue,
        sum(case
            when date_part('day', current_date()) >= date_part('day', r.revenue_date) and rs.is_mrr = true
                then r.revenue_in_usd
            else 0
        end) as mtd_mrr,
        lag(mrr, 1, 0) over (partition by r.organization_id, revenue_category_aggregation order by analysed_month) as last_month_mrr,
        lag(mrr, 2, 0) over (partition by r.organization_id, revenue_category_aggregation order by analysed_month) as two_month_mrr,
        sum(total_revenue)
            over (partition by r.organization_id, revenue_category_aggregation, analysed_year order by analysed_month)
            as yearly_revenue

    from {{ ref('fact_revenues') }} as r --analytics.dbt_revenue.fact_revenues r
        left join {{ ref('dim_revenue_stream') }} as rs
            on r.revenue_stream_id = rs.revenue_stream_id
    where
        rs.revenue_category in ('EOR', 'Contractor fees', 'Deel shield', 'Premium', 'EOR immigration fees', 'Background Checks Fee')
    group by 1, 2, 3, 4
),

union_categories as (--joining all products together
    --to have all products where one line will be one month, org and product, we are using union all by revenue category
    --using the respective fields from the respective CTEs we built above
    select
        fact_org.analysed_month,
        fact_org.analysed_year,
        fact_org.organization_id,
        fact_org.account_owner_id,
        fact_org.partnership_manager_id,
        'EOR' as revenue_category,
        coalesce(fcp.new_eor_contracts, 0) as new_active_contracts,
        coalesce(fcp.total_eor_contracts_active, 0) as total_active_contracts,
        total_active_contracts - new_active_contracts as renewing_active_contracts,
        coalesce(fact_org.total_eor_contracts_payable, 0) as total_payable_contracts,
        coalesce(fcp.total_eor_deposits, 0) as total_deposits,
        coalesce(fact_org.eor_revenue, 0) as total_revenue_usd,
        coalesce(fr.new_revenue, 0) as new_revenue_usd,
        coalesce(fr.mrr, 0) as mrr,
        coalesce(fr.mtd_mrr, 0) as mtd_mrr,
        coalesce(fr.last_month_mrr, 0) as last_month_mrr,
        coalesce(fr.two_month_mrr, 0) as two_month_mrr,
        coalesce(fr.yearly_revenue, 0) as yearly_revenue

    from
        fact_org
        left join fact_client_premium as fcp
            on
                fact_org.analysed_month = fcp.analysed_month
                and fact_org.organization_id = fcp.organization_id
        left join fact_revenues as fr
            on
                fact_org.analysed_month = fr.analysed_month
                and fact_org.organization_id = fr.organization_id
                and fr.revenue_category_aggregation = 'EOR'

    union all

    select
        fact_org.analysed_month,
        fact_org.analysed_year,
        fact_org.organization_id,
        fact_org.account_owner_id,
        fact_org.partnership_manager_id,
        'IC' as revenue_category,
        coalesce(fcp.new_ic_contracts, 0) as new_active_contracts,
        coalesce(fcp.contractor_contracts_active, 0) as total_active_contracts,
        total_active_contracts - new_active_contracts as renewing_active_contracts,
        coalesce(fact_org.contractor_contracts_payable, 0) as total_payable_contracts,
        0 as total_deposits,
        coalesce(fact_org.contractor_revenue, 0) as total_revenue_usd,
        coalesce(fr.new_revenue, 0) as new_revenue_usd,
        coalesce(fr.mrr, 0) as mrr,
        coalesce(fr.mtd_mrr, 0) as mtd_mrr,
        coalesce(fr.last_month_mrr, 0) as last_month_mrr,
        coalesce(fr.two_month_mrr, 0) as two_month_mrr,
        coalesce(fr.yearly_revenue, 0) as yearly_revenue
    from
        fact_org
        left join fact_client_premium as fcp
            on
                fact_org.analysed_month = fcp.analysed_month
                and fact_org.organization_id = fcp.organization_id
        left join fact_revenues as fr
            on
                fact_org.analysed_month = fr.analysed_month
                and fact_org.organization_id = fr.organization_id
                and fr.revenue_category_aggregation = 'IC'

    union all

    select
        fact_org.analysed_month,
        fact_org.analysed_year,
        fact_org.organization_id,
        fact_org.account_owner_id,
        fact_org.partnership_manager_id,
        'Shield' as revenue_category,
        coalesce(fcp.new_shield_contracts, 0) as new_active_contracts,
        coalesce(fcp.shield_contracts_active, 0) as total_active_contracts,
        total_active_contracts - new_active_contracts as renewing_active_contracts,
        coalesce(fact_org.shield_contracts_payable, 0) as total_payable_contracts,
        coalesce(fcp.total_shield_deposits, 0) as total_deposits,
        coalesce(fact_org.shield_revenue, 0) as total_revenue_usd,
        coalesce(fr.new_revenue, 0) as new_revenue_usd,
        coalesce(fr.mrr, 0) as mrr,
        coalesce(fr.mtd_mrr, 0) as mtd_mrr,
        coalesce(fr.last_month_mrr, 0) as last_month_mrr,
        coalesce(fr.two_month_mrr, 0) as two_month_mrr,
        coalesce(fr.yearly_revenue, 0) as yearly_revenue
    from
        fact_org
        left join fact_client_premium as fcp
            on
                fact_org.analysed_month = fcp.analysed_month
                and fact_org.organization_id = fcp.organization_id
        left join fact_revenues as fr
            on
                fact_org.analysed_month = fr.analysed_month
                and fact_org.organization_id = fr.organization_id
                and fr.revenue_category_aggregation = 'Shield'

    union all

    select
        fact_org.analysed_month,
        fact_org.analysed_year,
        fact_org.organization_id,
        fact_org.account_owner_id,
        fact_org.partnership_manager_id,
        'Deel Premium' as revenue_category,
        coalesce(fcp.new_premium_contracts, 0) as new_active_contracts,
        coalesce(fcp.active_premium_contracts, 0) as total_active_contracts,
        total_active_contracts - new_active_contracts as renewing_active_contracts,
        coalesce(fcp.payable_premium_contracts, 0) as total_payable_contracts,
        0 as total_deposits,
        coalesce(fact_org.premium_revenue, 0) as total_revenue_usd,
        coalesce(fr.new_revenue, 0) as new_revenue_usd,
        coalesce(fr.mrr, 0) as mrr,
        coalesce(fr.mtd_mrr, 0) as mtd_mrr,
        coalesce(fr.last_month_mrr, 0) as last_month_mrr,
        coalesce(fr.two_month_mrr, 0) as two_month_mrr,
        coalesce(fr.yearly_revenue, 0) as yearly_revenue
    from
        fact_org
        left join fact_client_premium as fcp
            on
                fact_org.analysed_month = fcp.analysed_month
                and fact_org.organization_id = fcp.organization_id
        left join fact_revenues as fr
            on
                fact_org.analysed_month = fr.analysed_month
                and fact_org.organization_id = fr.organization_id
                and fr.revenue_category_aggregation = 'Deel Premium'

    union all

    select
        fact_org.analysed_month,
        fact_org.analysed_year,
        fact_org.organization_id,
        fact_org.account_owner_id,
        fact_org.partnership_manager_id,
        'Background Checks Fee' as revenue_category,
        0 as new_active_contracts,
        0 as total_active_contracts,
        0 as renewing_active_contracts,
        coalesce(fr.count_contracts, 0) as total_payable_contracts,
        0 as total_deposits,
        coalesce(fr.total_revenue, 0) as total_revenue_usd,
        coalesce(fr.new_revenue, 0) as new_revenue_usd,
        coalesce(fr.mrr, 0) as mrr,
        coalesce(fr.mtd_mrr, 0) as mtd_mrr,
        coalesce(fr.last_month_mrr, 0) as last_month_mrr,
        coalesce(fr.two_month_mrr, 0) as two_month_mrr,
        coalesce(fr.yearly_revenue, 0) as yearly_revenue
    from
        fact_org
        left join fact_revenues as fr
            on
                fact_org.analysed_month = fr.analysed_month
                and fact_org.organization_id = fr.organization_id
                and fr.revenue_category_aggregation in ('Background Checks Fee')

    union all

    select
        fact_org.analysed_month,
        fact_org.analysed_year,
        fact_org.organization_id,
        fact_org.account_owner_id,
        fact_org.partnership_manager_id,
        'EOR immigration fees' as revenue_category,
        0 as new_active_contracts,
        0 as total_active_contracts,
        0 as renewing_active_contracts,
        coalesce(fr.count_contracts, 0) as total_payable_contracts,
        0 as total_deposits,
        coalesce(fr.total_revenue, 0) as total_revenue_usd,
        coalesce(fr.new_revenue, 0) as new_revenue_usd,
        coalesce(fr.mrr, 0) as mrr,
        coalesce(fr.mtd_mrr, 0) as mtd_mrr,
        coalesce(fr.last_month_mrr, 0) as last_month_mrr,
        coalesce(fr.two_month_mrr, 0) as two_month_mrr,
        coalesce(fr.yearly_revenue, 0) as yearly_revenue
    from
        fact_org
        left join fact_revenues as fr
            on
                fact_org.analysed_month = fr.analysed_month
                and fact_org.organization_id = fr.organization_id
                and fr.revenue_category_aggregation in ('EOR immigration fees')


),

final as (

    select distinct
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
    where uc.organization_id is not null

    union all

    select distinct
        uc.analysed_month,
        uc.analysed_year,
        uc.organization_id,
        uc.account_owner_id,
        uc.partnership_manager_id,
        'All Categories' as revenue_category,
        sum(uc.new_active_contracts) over (partition by uc.organization_id, uc.analysed_month) as new_active_contracts,
        sum(uc.total_active_contracts) over (partition by uc.organization_id, uc.analysed_month) as total_active_contracts,
        sum(uc.renewing_active_contracts) over (partition by uc.organization_id, uc.analysed_month) as renewing_active_contracts,
        sum(uc.total_payable_contracts) over (partition by uc.organization_id, uc.analysed_month) as total_payable_contracts,
        sum(uc.total_deposits) over (partition by uc.organization_id, uc.analysed_month) as total_deposits,
        sum(uc.total_revenue_usd) over (partition by uc.organization_id, uc.analysed_month) as total_revenue_usd,
        sum(uc.new_revenue_usd) over (partition by uc.organization_id, uc.analysed_month) as new_revenue_usd,
        round(
            sum(uc.total_revenue_usd) over (partition by uc.organization_id, uc.analysed_month)
            - sum(uc.new_revenue_usd) over (partition by uc.organization_id, uc.analysed_month), 2
        ) as renewing_revenue,
        sum(uc.mrr) over (partition by uc.organization_id, uc.analysed_month) as mrr,
        sum(uc.mtd_mrr) over (partition by uc.organization_id, uc.analysed_month) as mtd_mrr,
        sum(uc.last_month_mrr) over (partition by uc.organization_id, uc.analysed_month) as last_month_mrr,
        sum(uc.two_month_mrr) over (partition by uc.organization_id, uc.analysed_month) as two_month_mrr,
        sum(uc.total_revenue_usd) over (partition by uc.organization_id, uc.analysed_year order by uc.analysed_month) as yearly_revenue


    from
        union_categories as uc

    where uc.organization_id is not null

)

select * from final
