{{ config(
    materialized = 'table',
    schema = 'revops',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['hourly']
  )
}}

with fact_org as (--dimensions and measures of active contracts, payable contracts and revenue from fact_org_activity
    select
        date::date as analysed_month,
        organization_id,
    --active contracts
    --fact_org_activity prints more than one line per month in some cases where one will be 0 and other the real contract number
        sum(distinct total_eor_contracts_active) as total_eor_contracts_active,
        sum(distinct contractor_contracts_active) as contractor_contracts_active,
        sum(distinct shield_contracts_active) as shield_contracts_active,
    -- payable contracts
    --same situation as above
        sum(distinct total_eor_contracts_payable) as total_eor_contracts_payable,
        sum(distinct contractor_contracts_payable) as contractor_contracts_payable,
        sum(distinct shield_contracts_payable) as shield_contracts_payable,
    --revenue
    --different than contract, revenue will be splited on on both lines comparing with fact_revenues, so sum() will fix it
        sum(eor_revenue) as eor_revenue,
        sum(contractor_revenue) as contractor_revenue,
        sum(shield_revenue) as shield_revenue,
        sum(premium_revenue) as premium_revenue
    from {{ ref('fact_organization_activity') }}
    where analysed_month < date_trunc('month', current_date())
    group by 1, 2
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
        c.is_premium
        and fi.is_paid
    group by 1, 2
),

fact_client_premium as (--on fact_org_activity, we don't have contract info for premium and new active contracts, so we are bringing from fact_client_act
    select
        date_trunc('month', fca.day)::date as analysed_month,
        fca.organization_id,
        sum(fca.count_active_premium_contracts) as active_premium_contracts,
        sum(pp.payable_contracts) as payable_premium_contracts,
        sum(fca.count_active_premium_contracts_new) as new_premium_contracts,
        sum(fca.count_eor_contracts_active_new) as new_eor_contracts,
        sum(fca.count_contractor_contracts_active_new) as new_ic_contracts,
        sum(fca.count_active_shielded_contracts_new) as new_shield_contracts
    from
        {{ ref('fact_client_activity') }} as fca
        left join premium_payables as pp
            on pp.issued_month = date_trunc('month', fca.day)
            and pp.organization_id = fca.organization_id
    where
        fca.is_month_last_day_or_now = 1
        and analysed_month < date_trunc('month', current_date())
    group by 1, 2
),

base as (--joining all products together
    --to have all products where one line will be one month, org and product, we are using union all by revenue category
    --using the respective fields from the respective CTEs we built above
    select
        fr.analysed_month,
        fr.organization_id,
        'EOR' as revenue_category,
        ifnull(fcp.new_eor_contracts, 0) as new_active_contracts,
        ifnull(fr.total_eor_contracts_active, 0) as total_active_contracts,
        total_active_contracts - new_active_contracts as renewing_active_contracts,
        ifnull(fr.total_eor_contracts_payable, 0) as total_payable_contracts,
        ifnull(fr.eor_revenue, 0) as revenue_usd
    from
        fact_org as fr
        left join fact_client_premium as fcp
            on fcp.analysed_month = fr.analysed_month
            and fcp.organization_id = fr.organization_id

    union all

    select
        fr.analysed_month,
        fr.organization_id,
        'IC' as revenue_category,
        ifnull(fcp.new_ic_contracts, 0) as new_active_contracts,
        ifnull(fr.contractor_contracts_active, 0) as total_active_contracts,
        total_active_contracts - new_active_contracts as renewing_active_contracts,
        ifnull(fr.contractor_contracts_payable, 0) as total_payable_contracts,
        ifnull(fr.contractor_revenue, 0) as revenue_usd
    from
        fact_org as fr
        left join fact_client_premium as fcp
            on fcp.analysed_month = fr.analysed_month
            and fcp.organization_id = fr.organization_id

    union all

    select
        fr.analysed_month,
        fr.organization_id,
        'Shield' as revenue_category,
        ifnull(fcp.new_shield_contracts, 0) as new_active_contracts,
        ifnull(fr.shield_contracts_active, 0) as total_active_contracts,
        total_active_contracts - new_active_contracts as renewing_active_contracts,
        ifnull(fr.shield_contracts_payable, 0) as total_payable_contracts,
        ifnull(fr.shield_revenue, 0) as revenue_usd
    from
        fact_org as fr
        left join fact_client_premium as fcp
            on fcp.analysed_month = fr.analysed_month
            and fcp.organization_id = fr.organization_id

    union all

    select
        fr.analysed_month,
        fr.organization_id,
        'Premium' as revenue_category,
        ifnull(fcp.new_premium_contracts, 0) as new_active_contracts,
        ifnull(fcp.active_premium_contracts, 0) as total_active_contracts,
        total_active_contracts - new_active_contracts as renewing_active_contracts,
        ifnull(fcp.payable_premium_contracts, 0) as total_payable_contracts,
        ifnull(fr.premium_revenue, 0) as revenue_usd
    from
        fact_org as fr
        left join fact_client_premium as fcp
            on fcp.analysed_month = fr.analysed_month
            and fcp.organization_id = fr.organization_id

    union all

    select --for all products, we are summing all above
        fr.analysed_month,
        fr.organization_id,
        'All Categories' as revenue_category,
        ifnull(fcp.new_premium_contracts, 0) + ifnull(fcp.new_shield_contracts, 0) + ifnull(fcp.new_ic_contracts, 0) + ifnull(fcp.new_eor_contracts, 0) as new_active_contracts,
        ifnull(fcp.active_premium_contracts, 0) + ifnull(fr.shield_contracts_active, 0) + ifnull(fr.contractor_contracts_active, 0) + ifnull(fr.total_eor_contracts_active, 0) as total_active_contracts,
        total_active_contracts - new_active_contracts as renewing_active_contracts,
        ifnull(fcp.payable_premium_contracts,0) + ifnull(fr.shield_contracts_payable,0) + ifnull(fr.contractor_contracts_payable,0) + ifnull(fr.total_eor_contracts_payable,0) as total_payable_contracts,
        ifnull(fr.premium_revenue, 0) + ifnull(fr.shield_revenue, 0) + ifnull(fr.contractor_revenue, 0) + ifnull(fr.eor_revenue, 0) as revenue_usd
    from
        fact_org as fr
        left join fact_client_premium as fcp
            on fcp.analysed_month = fr.analysed_month
            and fcp.organization_id = fr.organization_id
),

final as (
    select distinct
        {{ dbt_utils.surrogate_key(['b.analysed_month','b.organization_id', 'b.revenue_category']) }} as revops_monthly_product_metrics_id,
        b.analysed_month,
        b.organization_id,
        do.account_id,
        b.revenue_category,
        b.new_active_contracts,
        b.total_active_contracts,
        b.renewing_active_contracts,
        b.total_payable_contracts,
        b.revenue_usd
    from
        base as b
        --joining dim_organizations to add the account_id
        left join {{ ref('dim_organization') }} as do
            on do.organization_id = b.organization_id
)

select *
from final
where organization_id is not null
