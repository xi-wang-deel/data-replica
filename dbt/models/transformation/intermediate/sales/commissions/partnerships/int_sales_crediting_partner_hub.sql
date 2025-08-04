-- int_sales_crediting_partner_hub

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['daily']
) }}

with

pro_start as (
    select
        pro.account_id,
        min(least_ignore_nulls(opp.onboarding_date, opp.closed_won_date)) as pro_starting_date
    from {{ ref('int_sales_crediting_resellers_pros') }} as pro
        left join {{ ref('int_salesforce_opportunities') }} as opp
            on pro.opportunity_id = opp.opportunity_id
    group by all
    having pro_starting_date is not null
),

first_revenue_product as (
    select
        frb.account_id,
        frb.primary_product_code,
        min(frb.revenue_date) as first_revenue_date,
        min(iff(frb.revenue_date >= pro.pro_starting_date, frb.revenue_date, null)) as first_revenue_date_after_pro,
        first_revenue_date < first_revenue_date_after_pro as is_existing
    from {{ ref('fact_revenues_base') }} as frb
        inner join pro_start as pro
            on frb.account_id = pro.account_id
    where frb.new_revenue_type = 'SaaS Subscription'
    group by all
),

first_revenue as (
    select
        account_id,
        min(first_revenue_date_after_pro) as first_revenue_date_after_pro
    from first_revenue_product
    group by all
),

-- Get the latest PRO per account
latest_pros as (
    select
        account_id,
        partner_account_id,
        partner_account_name,
        partner_relationship_name,
        type,
        pro_created_date
    from {{ ref('int_salesforce_partner_relationship') }}
    where partner_account_id is not null
    qualify row_number() over (partition by account_id order by pro_created_date desc nulls last) = 1
),

partner_account as (
    select
        account_id,
        partner_commercial_model,
        partner_offer_amount as partner_offer_amount_raw,
        case
            when
                partner_commercial_model = 'Referral - Revenue Share'
                and partner_offer_amount is null
                then 0.2
            when
                partner_commercial_model = 'Referral - Revenue Share'
                and partner_offer_amount > 0.25
                then 0.2
            else partner_offer_amount
        end as partner_offer_amount
    from {{ ref('stg_salesforce_deel__accounts') }}
),

base as (
    select
        frb.account_id,
        bo.organization_id,
        bo.account_name,
        frb.primary_product_code,
        lp.partner_account_id,
        lp.partner_account_name,
        lp.partner_relationship_name,
        lp.type,
        lp.pro_created_date,
        cwe.partner_account_id is not null and cwe.crediting_window_months is null as is_perpetuity_eligible,
        pac.partner_commercial_model,
        pac.partner_offer_amount,
        date_trunc('month', frb.revenue_date) as revenue_month,
        date_trunc('month', fr.first_revenue_date_after_pro) as first_revenue_month,
        sum(frb.mrr_in_usd) as credited_mrr,
        iff(frp.is_existing, 'existing_product', 'cross_sell') as revenue_type,
        case
            when pac.partner_commercial_model = 'Referral - Revenue Share'
                then credited_mrr * pac.partner_offer_amount
            when pac.partner_commercial_model = 'Referral - Bonus' and revenue_month = first_revenue_month
                then pac.partner_offer_amount
            else 0
        end as partner_payout_amount
    from {{ ref('fact_revenues_base') }} as frb
        inner join first_revenue as fr
            on frb.account_id = fr.account_id
        inner join first_revenue_product as frp
            on
                frb.account_id = frp.account_id
                and frb.primary_product_code = frp.primary_product_code
        left join latest_pros as lp
            on frb.account_id = lp.account_id
        left join {{ ref('partnership_crediting_window_exceptions') }} as cwe
            on lp.partner_account_id = cwe.partner_account_id
        left join partner_account as pac
            on lp.partner_account_id = pac.account_id
        left join {{ ref('base_organization') }} as bo
            on frb.account_id = bo.account_id
        left join {{ ref('stg_deel_revenue__revenue_streams') }} as rs
            on frb.revenue_stream_id = rs.revenue_stream_id
    where
            frb.revenue_date >= fr.first_revenue_date_after_pro
        and (
            -- For partners eligible for perpetuity, there's no end date for the crediting window;
            is_perpetuity_eligible = true
            -- otherwise, apply the default 12-month window (overridden if exception exists)
            or frb.revenue_date <= dateadd(
                month,
                coalesce(cwe.crediting_window_months, 12),
                fr.first_revenue_date_after_pro
            )
        )
        and (
            lp.type in ('Partner - Direct', 'Partner - Re-attribution')
            or (
                lp.type in ('Partner - Expansion', 'Partner - Support - Expansion')
                and 
                    (not frp.is_existing
                    or
                    -- Klorbo / Tekton exception
                    (lp.partner_account_id = '001Vw000009lZV0IAM' and frb.account_id = '0014P00003CjEJqQAN')
                    )
            )
        )
        and (
            pac.partner_commercial_model = 'Referral - Revenue Share'
            or (
                pac.partner_commercial_model = 'Referral - Bonus'
                and revenue_month = first_revenue_month
            )
        )
        and rs.is_saas
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['account_id', 'primary_product_code', 'partner_relationship_name', 'revenue_month']) }} as uid,
        *
    from base
)

select * from final