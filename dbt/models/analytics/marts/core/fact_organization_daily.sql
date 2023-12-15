-- fact_organization_daily.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with distinct_business_unit as ( -- get all revenues records
    select distinct business_unit
    from {{ ref('business_unit_revenue_mapping') }}

    union all

    select 'n/a'
),


date_org_spine as (
    select distinct
        d.date,
        d.is_week_last_day_or_now,
        d.is_month_last_day_or_now,
        d.is_quarter_last_day_or_now,
        d.is_year_last_day_or_now,
        org.organization_id,
        org.account_id,
        dbu.business_unit
    from
        {{ ref('dim_date') }} as d
        left join {{ ref('base_organization') }} as org
            on d.date between org.created_at::date and current_date() -- what date would we want to filter out churned orgs?
        left join distinct_business_unit as dbu
    where d.date between '2018-11-14' and current_date()
--         and organization_id in (3742, 4936, 64939, 24695)
),

account_owner_by_org_by_day as (
    select
        partition_date,
        account_id,
        account_owner_id as owner_id,
        organization_id,
        first_account_owner_id,
        {{ dbt_utils.generate_surrogate_key(['partition_date', 'organization_id']) }} as unique_key
    from {{ ref('int_salesforce_accounts_daily') }}
),

first_account_owners as (
    -- We need a separate CTE that can be joined on organization_id only, for when revenue date comes before the org's
    -- first partition_date
    select
        organization_id,
        max(first_account_owner_id) as owner_id,
        max(account_id) as account_id
    from account_owner_by_org_by_day
    group by 1
),

contracts_active_by_org_by_day as (
    select *
    from {{ ref('int_organization_contracts_daily') }}
),

-- contracts_payable_by_org_by_day as (),

revenue_by_org_by_day as (
    select *
    from {{ ref('int_organization_revenue_daily') }}
),

invoices_paid_by_org_by_day as (
    select *
    from {{ ref('int_organization_invoices_paid_daily') }}
),
--
csat_ratings_by_org_by_day as (
    select *
    from {{ ref('int_organization_csat_daily') }}
),
--
payments_by_org_by_day as (
    select *
    from {{ ref('int_organization_payments_daily') }}
),
--
zd_tickets_by_org_by_day as (
    select *
    from {{ ref('int_organization_zd_tickets_daily') }}
),
--
gmv_by_org_by_day as (
    select *
    from {{ ref('int_organization_gmv_daily') }}
),
--
engage_plugins_by_org_by_day as (
    select *
    from {{ ref('int_organization_engage_daily') }}
),
--
equities_by_org_by_day as (
    select *
    from {{ ref('int_organization_equities_daily') }}
),
--
api_usage_by_org_by_day as (
    select *
    from {{ ref('int_organization_api_daily') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['dos.date', 'dos.organization_id', 'dos.business_unit']) }} as unique_key,
        dos.date,
        dos.is_week_last_day_or_now,
        dos.is_month_last_day_or_now,
        dos.is_quarter_last_day_or_now,
        dos.is_year_last_day_or_now,
        dos.organization_id,
        dos.account_id,
        coalesce(aood.owner_id, fao.owner_id, 'no_owner_found') as account_owner_id,
        dos.business_unit,

--         coalesce(
--             caod.product_type,
--             zd_tickets.product_type,
--             rod.product_type,
--             api.product_type,
--             ep.product_type,
--             equ.product_type,
--             csat.product_type,
--             payments.product_type,
--             ipod.product_type,
--             gmv.product_type
--         ) as product_type,

        -- contracts
        caod.contracts_active,
--         caod.eor_contracts_active,
--         caod.milestone_contracts_active,
--         caod.fixed_contracts_active,
--         caod.payg_contracts_active,
--         caod.shielded_contracts_active,
--         caod.hris_contracts_active,
--         caod.gp_contracts_active,
--         caod.peo_contracts_active,

        -- terminations
        caod.terminations_executed,
        caod.terminations_addressable_executed,

        -- contract migrations
        caod.eor_contracts_gp_migrated,

        -- contract addons
        caod.addons_active,
--         caod.benefits_active,
--         caod.shield_active,
--         caod.hofy_active,
--         caod.wework_active,
--         caod.nda_active,
--         caod.background_check_active,

--         -- equity products created
        equ.equities_created,
--
--         -- engage plugins active
        ep.engage_plugins_active,
--
--         -- payment product usage
        payments.deel_cards_active,
        payments.deel_advances_used,
--
--         -- api usage
        api.api_calls_requested,
--
        -- count zd tickets
        zd_tickets.zd_tickets_created,

--         -- csat ratings
        csat.reviews_submitted,
        csat.good_reviews_submitted,
        csat.bad_reviews_submitted,
        csat.neutral_reviews_submitted,
--
--         -- invoices
        ipod.invoices_paid,
        ipod.amount_usd_paid,
--         ipod.contractor_invoices_paid,
--         ipod.contractor_amount_usd_paid,
--         ipod.contractor_fx_invoices_paid,
--         ipod.contractor_fx_amount_usd_paid,
--         ipod.deel_invoices_paid,
--         ipod.deel_amount_usd_paid,
--         ipod.deel_fx_invoices_paid,
--         ipod.deel_fx_amount_usd_paid,
--         ipod.mass_pay_invoices_paid,
--         ipod.mass_pay_amount_usd_paid,
--         ipod.mass_pay_fx_invoices_paid,
--         ipod.mass_pay_fx_amount_usd_paid,
--
--         -- gmv
        gmv.gmv_amount_usd,
        gmv.gmv_paid_amount_usd,
        gmv.gmv_processing_amount_usd,
        gmv.gmv_pending_amount_usd,
        gmv.gmv_open_amount_usd,

        -- revenues, MRR, & ARR
        rod.revenue_usd,
        rod.mrr_usd,
        rod.arr_usd,
--         rod.eor_revenue_usd,
--         rod.contractor_revenue_usd,
--         rod.shield_revenue_usd,
--         rod.equipment_revenue_usd,
--         rod.dpa_revenue_usd,
--         rod.premium_revenue_usd,
--         rod.other_revenue_usd,
--         rod.eor_mrr_usd,
--         rod.contractor_mrr_usd,
--         rod.shield_mrr_usd,
--         rod.other_mrr_usd,
--         rod.eor_arr_usd,
--         rod.contractor_arr_usd,
--         rod.shield_arr_usd,
--         rod.other_arr_usd,

        -- boolean check
        rod.revenue_usd > 0 or caod.contracts_active > 0 as is_organization_active
    from
        date_org_spine as dos
        left join account_owner_by_org_by_day as aood
            on
                dos.date::date = aood.partition_date::date
                and dos.organization_id = aood.organization_id
        left join first_account_owners as fao
            on dos.organization_id = fao.organization_id
        left join contracts_active_by_org_by_day as caod
            on
                dos.date::date = caod.date::date
                and dos.organization_id::text = caod.organization_id::text
                and dos.business_unit = caod.business_unit
        left join revenue_by_org_by_day as rod
            on
                dos.date::date = rod.date::date
                and dos.organization_id::text = rod.organization_id::text
                and dos.business_unit = rod.business_unit
        left join invoices_paid_by_org_by_day as ipod
            on
                dos.date::date = ipod.date::date
                and dos.organization_id = ipod.organization_id
                and dos.business_unit = ipod.business_unit
        left join csat_ratings_by_org_by_day as csat
            on
                dos.date::date = csat.date::date
                and dos.organization_id = csat.organization_id
                and dos.business_unit = csat.business_unit
        left join payments_by_org_by_day as payments
            on
                payments.date::date = dos.date::date
                and dos.organization_id = payments.organization_id
                and dos.business_unit = payments.business_unit
        left join zd_tickets_by_org_by_day as zd_tickets
            on
                zd_tickets.date::date = dos.date::date
                and dos.organization_id = zd_tickets.organization_id
                and dos.business_unit = zd_tickets.business_unit
        left join gmv_by_org_by_day as gmv
            on
                gmv.date::date = dos.date::date
                and dos.organization_id = gmv.organization_id
                and dos.business_unit = gmv.business_unit
        left join engage_plugins_by_org_by_day as ep
            on
                dos.date::date = ep.date::date
                and dos.organization_id = ep.organization_id
                and dos.business_unit = ep.business_unit
        left join equities_by_org_by_day as equ
            on
                dos.date::date = equ.date
                and dos.organization_id = equ.organization_id
                and dos.business_unit = equ.business_unit
        left join api_usage_by_org_by_day as api
            on
                dos.date::date = api.date
                and dos.organization_id = api.organization_id
                and dos.business_unit = api.business_unit
)

select *
from final
