-- rpt_sales_crediting_partners_hub

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ['daily']
) }}

/*=========================================================================================================
  THIS IS A TEMP MODEL
  THIS MODEL WAS CREATED BASED ON A POC QUERY FROM AHMED SYED WITH INFORMATION THAT WILL BE USED TO SERVE
  TO DEEL PARTNERS IN THE PARTENR HUB IN ADMIN

  ONCE THE INITIAL PRODUCT IS VALIDATE WE NEED TO CONVERT IT TO A PROPER MODEL IN OUR SALES INFRA AND
  REPLACE TEH DOWNSTREAM DEPENDENCY OF THE OUTBOUND TABLE
=========================================================================================================*/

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
    from {{ ref('salesforce_partner_relationship') }}
    where partner_account_id is not null
    qualify row_number() over (partition by account_id order by pro_created_date desc nulls last) = 1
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
        pac.partner_commercial_model_c as partner_commercial_model,
        pac.partner_offer_amount_c,
        case
            when
                pac.partner_commercial_model_c = 'Referral - Revenue Share'
                and pac.partner_offer_amount_c is null
                then 0.2
            when
                pac.partner_commercial_model_c = 'Referral - Revenue Share'
                and pac.partner_offer_amount_c > 0.25
                then 0.2
            else pac.partner_offer_amount_c
        end as partner_offer_amount,
        date_trunc('month', frb.revenue_date) as revenue_month,
        date_trunc('month', fr.first_revenue_date_after_pro) as first_revenue_month,
        sum(frb.mrr_in_usd) as credited_mrr,
        iff(frp.is_existing, 'exisiting_product', 'cross_sell') as revenue_type,
        case
            when pac.partner_commercial_model_c = 'Referral - Revenue Share'
                then credited_mrr * partner_offer_amount
            when pac.partner_commercial_model_c = 'Referral - Bonus' and revenue_month = first_revenue_month
                then pac.partner_offer_amount_c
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
        left join {{ source('salesforce', 'account') }} as pac
            on lp.partner_account_id = pac.id
        {# left join {{ ref('salesforce_accounts') }} as cac
            on frb.account_id = cac.account_id #}
        left join {{ ref('base_organization' ) }} as bo
            on frb.account_id = bo.account_id
        left join {{ ref('dim_revenue_stream') }} as drs
            on frb.revenue_stream_id = drs.revenue_stream_id
    where
        frb.revenue_date between fr.first_revenue_date_after_pro
        and fr.first_revenue_date_after_pro + interval '12 months'
        and (
            lp.type in ('Partner - Direct', 'Partner - Re-attribution')
            or (
                lp.type in ('Partner - Expansion', 'Partner - Support - Expansion')
                and not frp.is_existing
            )
        )
        and (
            pac.partner_commercial_model_c = 'Referral - Revenue Share'
            or (
                pac.partner_commercial_model_c = 'Referral - Bonus'
                and revenue_month = first_revenue_month
            )
        )
        and drs.is_saas
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['account_id', 'primary_product_code', 'partner_relationship_name', 'revenue_month']) }} as uid,
        *
    from base
)

select * from final
