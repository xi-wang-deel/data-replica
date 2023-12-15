-- fact_organization_monthly.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import date values for date spine
    select distinct date_trunc(month, date) as date
    from {{ ref('dim_date') }}
    where date between '2018-11-14' and current_date()
),

-- -- Todo: move mapping to upstream models
distinct_bu as (
    select distinct business_unit from {{ ref('business_unit_revenue_mapping') }}
),
--
-- distinct_ctm_bu as (
--     select distinct contract_type_main, business_unit from {{ ref('business_unit_contract_mapping') }}
-- ),

organization_daily_stats as (
    select *
    from {{ ref('fact_organization_daily') }}
),

active_org_ranges as ( -- Union all datasets with start and end date per object
    select
        organization_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from organization_daily_stats
    group by 1
),

combined_org_ranges as ( -- get start and end date per org per - used in date spine
    select
        organization_id,
        min(start_date)::date as start_date,
        max(end_date)::date as end_date
    from active_org_ranges
    group by 1
),

active_org_date_spine as ( -- create spine using start and end dates for each org
    select
        d.date,
        round(cor.organization_id, 0)::string as organization_id,
        burm.business_unit
    from
        date_base as d
        left join combined_org_ranges as cor
            on d.date::date between date_trunc(month, cor.start_date::date) and date_trunc(month, cor.end_date::date)
            -- use start and end date so that we have a record for each day in between
        left join distinct_bu as burm -- todo: need to define a MASTER mapping file so we have all options on org spine
-- no join key
),

revenue_contributions as (
    select
        date_trunc(month, date) as date,
        business_unit,
        organization_id,
        count(distinct contract_id) as revenue_contributing_contracts
    from {{ ref('int_contract_revenue_daily') }}
    where revenue_usd > 0
    group by 1, 2, 3
),

organization_monthly_agg as (
    select
        date_trunc(month, odc.date) as date,
        odc.organization_id,
        odc.business_unit,

        -- contracts
        sum(iff(odc.is_month_last_day_or_now = true, odc.contracts_active, null)) as contracts_active,
        -- terminations
        sum(odc.terminations_executed) as terminations_executed,
        sum(odc.terminations_addressable_executed) as terminations_addressable_executed,
        -- contract migrations
        sum(odc.eor_contracts_gp_migrated) as eor_contracts_gp_migrated,
        -- contract addons
        sum(iff(odc.is_month_last_day_or_now = true, odc.addons_active, null)) as addons_active,
        -- equity products created
        sum(odc.equities_created) as equities_created,
        -- engage plugins active
        sum(iff(odc.is_month_last_day_or_now = true, odc.engage_plugins_active, null)) as engage_plugins_active,
        -- payment product usage
        sum(iff(odc.is_month_last_day_or_now = true, odc.deel_cards_active, null)) as deel_cards_active,
        sum(odc.deel_advances_used) as deel_advances_used,
        -- api usage
        sum(odc.api_calls_requested) as api_calls_requested,
        -- count zd tickets
        sum(odc.zd_tickets_created) as zd_tickets_created,
        -- csat ratings
        sum(odc.reviews_submitted) as reviews_submitted,
        sum(odc.good_reviews_submitted) as good_reviews_submitted,
        sum(odc.bad_reviews_submitted) as bad_reviews_submitted,
        sum(odc.neutral_reviews_submitted) as neutral_reviews_submitted,
        -- invoices
        sum(odc.invoices_paid) as invoices_paid,
        sum(odc.amount_usd_paid) as amount_usd_paid,
        -- gmv
        sum(odc.gmv_amount_usd) as gmv_amount_usd,
        sum(odc.gmv_paid_amount_usd) as gmv_paid_amount_usd,
        sum(odc.gmv_processing_amount_usd) as gmv_processing_amount_usd,
        sum(odc.gmv_pending_amount_usd) as gmv_pending_amount_usd,
        sum(odc.gmv_open_amount_usd) as gmv_open_amount_usd,
        -- revenue contributing contracts
        sum(rc.revenue_contributing_contracts) as revenue_contributing_contracts,
        -- revenues, MRR, & ARR
        sum(odc.revenue_usd) as revenue_usd,
        sum(odc.mrr_usd) as mrr_usd,
        sum(odc.arr_usd) as arr_usd,
        -- boolean check
        boolor_agg(odc.is_organization_active) as is_organizations_active
    from organization_daily_stats as odc
        left join revenue_contributions as rc
            on
                odc.date = rc.date
                and rc.organization_id::text = odc.organization_id::text
                and odc.business_unit = rc.business_unit
    group by 1, 2, 3
),

final as ( -- join all aggregations together and use date spine to represent all days for organization
    select
        acods.date,
        acods.organization_id,
        acods.business_unit,

        oacd.contracts_active,
        -- terminations
        oacd.terminations_executed,
        oacd.terminations_addressable_executed,
        -- contract migrations
        oacd.eor_contracts_gp_migrated,
        -- contract addons
        oacd.addons_active,
        -- equity products created
        oacd.equities_created,
        -- engage plugins active
        oacd.engage_plugins_active,
        -- payment product usage
        oacd.deel_cards_active,
        oacd.deel_advances_used,
        -- api usage
        oacd.api_calls_requested,
        -- count zd tickets
        oacd.zd_tickets_created,
        -- csat ratings
        oacd.reviews_submitted,
        oacd.good_reviews_submitted,
        oacd.bad_reviews_submitted,
        oacd.neutral_reviews_submitted,
        -- invoices
        oacd.invoices_paid,
        round(oacd.amount_usd_paid, 2) as amount_usd_paid,
        -- gmv
        round(oacd.gmv_amount_usd, 2) as gmv_amount_usd,
        round(oacd.gmv_paid_amount_usd, 2) as gmv_paid_amount_usd,
        round(oacd.gmv_processing_amount_usd, 2) as gmv_processing_amount_usd,
        round(oacd.gmv_pending_amount_usd, 2) as gmv_pending_amount_usd,
        round(oacd.gmv_open_amount_usd, 2) as gmv_open_amount_usd,
        -- revenue producing contracts
        round(oacd.revenue_contributing_contracts, 2) as revenue_contributing_contracts,
        -- revenues, MRR, & ARR
        round(oacd.revenue_usd, 2) as revenue_usd,
        round(oacd.mrr_usd, 2) as mrr_usd,
        round(oacd.arr_usd, 2) as arr_usd,
        oacd.is_organizations_active
    from
        active_org_date_spine as acods
        left join organization_monthly_agg as oacd
            on
                acods.date = oacd.date
                and acods.organization_id = oacd.organization_id
                and acods.business_unit = oacd.business_unit
)

select *
from final
