--revops_monthly_product_metrics.sql
{{ config(
    materialized = 'table',
    schema = 'revops',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['hourly']
  )
}}

with account_owners as (
    select
        partition_date,
        account_id,
        account_owner_id,
        organization_id
    from {{ ref('int_salesforce_accounts_daily') }}
),

fact_org as (--dimensions and measures of active contracts, payable contracts and revenue from fact_org_activity
    select
        fca.date::date as analysed_month,
        fca.organization_id,
        ao.account_owner_id,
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
    where fca.date < current_date()
    group by 1, 2, 3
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

new_revenues as (
    select
        date_trunc('month', r.revenue_date) as analysed_month,
        r.organization_id,
        case
            when rs.revenue_category = 'EOR' then 'EOR'
            when rs.revenue_category = 'Contractor fees' then 'IC'
            when rs.revenue_category = 'Deel shield' then 'Shield'
            when rs.revenue_category = 'Premium' then 'Deel Premium'
        end as revenue_category,
        sum(r.revenue_in_usd) as new_revenue
    from {{ ref('fact_revenues') }} as r --analytics.dbt_revenue.fact_revenues r
        left join {{ ref('dim_revenue_stream') }} as rs
            on r.revenue_stream_id = rs.revenue_stream_id
    where
        r.is_new_contract = true
        and rs.revenue_category in ('EOR', 'Contractor fees', 'Deel shield', 'Premium')
    group by 1, 2, 3
),

historic_partnership_manager as (
    select
        date_trunc('month', aoh.partition_date) as analysed_month,
        asa.partner_ref_code,
        max(u.user_id) as partnership_manager_id
    from account_owners as aoh
        left join {{ ref('active_salesforce_accounts') }} as asa
            on aoh.account_id = asa.account_id
        left join {{ ref('active_salesforce_users') }} as u
            on
                aoh.account_owner_id = u.user_id
                and u.department = 'Partnerships'
    where
        asa.account_type = 'Partner'
        and asa.partner_ref_code is not null
    group by 1, 2
),

union_categories as (--joining all products together
    --to have all products where one line will be one month, org and product, we are using union all by revenue category
    --using the respective fields from the respective CTEs we built above
    select
        fr.analysed_month,
        fr.organization_id,
        fr.account_owner_id,
        'EOR' as revenue_category,
        coalesce(fcp.new_eor_contracts, 0) as new_active_contracts,
        coalesce(fcp.total_eor_contracts_active, 0) as total_active_contracts,
        total_active_contracts - new_active_contracts as renewing_active_contracts,
        coalesce(fr.total_eor_contracts_payable, 0) as total_payable_contracts,
        coalesce(fcp.total_eor_deposits, 0) as total_deposits,
        coalesce(fr.eor_revenue, 0) as total_revenue_usd,
        coalesce(nr.new_revenue, 0) as new_revenue_usd

    from
        fact_org as fr
        left join fact_client_premium as fcp
            on
                fr.analysed_month = fcp.analysed_month
                and fr.organization_id = fcp.organization_id
        left join new_revenues as nr
            on
                fr.analysed_month = nr.analysed_month
                and fr.organization_id = nr.organization_id
                and nr.revenue_category = 'EOR'

    union all

    select
        fr.analysed_month,
        fr.organization_id,
        fr.account_owner_id,
        'IC' as revenue_category,
        coalesce(fcp.new_ic_contracts, 0) as new_active_contracts,
        coalesce(fcp.contractor_contracts_active, 0) as total_active_contracts,
        total_active_contracts - new_active_contracts as renewing_active_contracts,
        coalesce(fr.contractor_contracts_payable, 0) as total_payable_contracts,
        0 as total_deposits,
        coalesce(fr.contractor_revenue, 0) as total_revenue_usd,
        coalesce(nr.new_revenue, 0) as new_revenue_usd
    from
        fact_org as fr
        left join fact_client_premium as fcp
            on
                fr.analysed_month = fcp.analysed_month
                and fr.organization_id = fcp.organization_id
        left join new_revenues as nr
            on
                fr.analysed_month = nr.analysed_month
                and fr.organization_id = nr.organization_id
                and nr.revenue_category = 'IC'

    union all

    select
        fr.analysed_month,
        fr.organization_id,
        fr.account_owner_id,
        'Shield' as revenue_category,
        coalesce(fcp.new_shield_contracts, 0) as new_active_contracts,
        coalesce(fcp.shield_contracts_active, 0) as total_active_contracts,
        total_active_contracts - new_active_contracts as renewing_active_contracts,
        coalesce(fr.shield_contracts_payable, 0) as total_payable_contracts,
        coalesce(fcp.total_shield_deposits, 0) as total_deposits,
        coalesce(fr.shield_revenue, 0) as total_revenue_usd,
        coalesce(nr.new_revenue, 0) as new_revenue_usd
    from
        fact_org as fr
        left join fact_client_premium as fcp
            on
                fr.analysed_month = fcp.analysed_month
                and fr.organization_id = fcp.organization_id
        left join new_revenues as nr
            on
                fr.analysed_month = nr.analysed_month
                and fr.organization_id = nr.organization_id
                and nr.revenue_category = 'Shield'

    union all

    select
        fr.analysed_month,
        fr.organization_id,
        fr.account_owner_id,
        'Deel Premium' as revenue_category,
        coalesce(fcp.new_premium_contracts, 0) as new_active_contracts,
        coalesce(fcp.active_premium_contracts, 0) as total_active_contracts,
        total_active_contracts - new_active_contracts as renewing_active_contracts,
        coalesce(fcp.payable_premium_contracts, 0) as total_payable_contracts,
        0 as total_deposits,
        coalesce(fr.premium_revenue, 0) as total_revenue_usd,
        coalesce(nr.new_revenue, 0) as new_revenue_usd
    from
        fact_org as fr
        left join fact_client_premium as fcp
            on
                fr.analysed_month = fcp.analysed_month
                and fr.organization_id = fcp.organization_id
        left join new_revenues as nr
            on
                fr.analysed_month = nr.analysed_month
                and fr.organization_id = nr.organization_id
                and nr.revenue_category = 'Deel Premium'

    union all

    select --for all products, we are summing all above
        fr.analysed_month,
        fr.organization_id,
        fr.account_owner_id,
        'All Categories' as revenue_category,
        coalesce(fcp.new_premium_contracts, 0)
        + coalesce(fcp.new_shield_contracts, 0)
        + coalesce(fcp.new_ic_contracts, 0)
        + coalesce(fcp.new_eor_contracts, 0) as new_active_contracts,
        coalesce(fcp.active_premium_contracts, 0)
        + coalesce(fcp.shield_contracts_active, 0)
        + coalesce(fcp.contractor_contracts_active, 0)
        + coalesce(fcp.total_eor_contracts_active, 0) as total_active_contracts,
        total_active_contracts - new_active_contracts as renewing_active_contracts,
        coalesce(fcp.payable_premium_contracts, 0)
        + coalesce(fr.shield_contracts_payable, 0)
        + coalesce(fr.contractor_contracts_payable, 0)
        + coalesce(fr.total_eor_contracts_payable, 0) as total_payable_contracts,
        coalesce(fcp.total_shield_deposits, 0) + coalesce(fcp.total_eor_deposits, 0) as total_deposits,
        coalesce(fr.premium_revenue, 0)
        + coalesce(fr.shield_revenue, 0)
        + coalesce(fr.contractor_revenue, 0)
        + coalesce(fr.eor_revenue, 0) as total_revenue_usd,
        sum(coalesce(nr.new_revenue, 0)) as new_revenue_usd

    from
        fact_org as fr
        left join fact_client_premium as fcp
            on
                fr.analysed_month = fcp.analysed_month
                and fr.organization_id = fcp.organization_id
        left join new_revenues as nr
            on
                fr.analysed_month = nr.analysed_month
                and fr.organization_id = nr.organization_id
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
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
        hpm.partnership_manager_id,
        uc.revenue_category,
        uc.new_active_contracts,
        uc.total_active_contracts,
        uc.renewing_active_contracts,
        uc.total_payable_contracts,
        uc.total_deposits,
        uc.total_revenue_usd,
        uc.new_revenue_usd,
        round(uc.total_revenue_usd - uc.new_revenue_usd, 2) as renewing_revenue,
        concat(uc.revenue_category, '_', do.account_id) as parent_external_id,
        concat(to_char(uc.analysed_month, 'YYYY-MM'), '_', uc.revenue_category, '_', do.account_id) as child_external_id
    from
        union_categories as uc
        --joining dim_organizations to add the account_id
        left join {{ ref('dim_organization') }} as do
            on uc.organization_id = do.organization_id
        left join {{ ref('active_salesforce_accounts') }} as asa
            on do.account_id = asa.account_id
        left join historic_partnership_manager as hpm
            on
                asa.partner_ref_code = hpm.partner_ref_code
                and uc.analysed_month = hpm.analysed_month
    where uc.organization_id is not null
)

select * from final
