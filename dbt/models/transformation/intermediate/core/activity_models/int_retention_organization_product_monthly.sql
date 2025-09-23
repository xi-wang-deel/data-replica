-- int_retention_organization_product_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

-- base inputs -----------------------------
with revenues as ( -- get all revenues records -- todo: move the definitions and transformations upstream
    select
        date_trunc(month, revenue_date) as date,
        new_revenue_type,
        case
            when business_unit is not null then lower(replace(trim(business_unit), ' ', '_'))
            else 'no_business_unit_attributed'
        end as business_unit,
        /*
         * The condition block checks whether a business unit is not null and applies the following 3 consecutive steps:
         *
         * - Trim: Removes any leading or trailing blank spaces.
         * - Replace: Replaces any spaces within the value with underscores
         * - Lower: Converts the string to lowercase.
         *
         * If null, it assigns 'no_business_unit_attributed'.
         */
        organization_id::text as organization_id,
        coalesce(primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        iff(
            new_revenue_type = 'SaaS Subscription'
            and new_revenue_stream != 'Health and Safety Training Fee',
            revenue_in_usd,
            null
        ) as saas_revenue_usd,
        revenue_in_usd
    from {{ ref('fact_revenues_base') }}
    where
        revenue_date is not null
        and revenue_date <= current_date()
        and organization_id is not null -- manual revenue streams cannot be reflected correctly in NRR
),

core_contracts_monthly as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id', 'business_unit', 'primary_product_code']) }} as c_unique_key,
        reporting_month,
        organization_id,
        primary_product_code,
        business_unit,
        boolor_agg(is_retained_start_of_month) as is_retained_start_of_month,
        boolor_agg(is_retained_end_of_month) as is_retained_end_of_month
    from {{ ref('int_retention_core_contracts_monthly') }}
    group by 1, 2, 3, 4, 5
),

legal_entities_monthly as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id', 'business_unit', 'primary_product_code']) }} as c_unique_key,
        reporting_month,
        organization_id,
        primary_product_code,
        business_unit,
        boolor_agg(is_retained_start_of_month) as is_retained_start_of_month,
        boolor_agg(is_retained_end_of_month) as is_retained_end_of_month
    from {{ ref('int_retention_legal_entities_monthly') }}
    group by 1, 2, 3, 4, 5
),

-- aggregations -----------------------------
tracked_ctes_unioned as (
    select * from core_contracts_monthly
    union all
    select * from legal_entities_monthly
),

revenue_metrics_monthly as ( -- group by month and list key revenue KPIs at org level
    select
        {{ dbt_utils.generate_surrogate_key(['date', 'organization_id', 'business_unit', 'primary_product_code']) }} as rmm_unique_key,
        organization_id,
        primary_product_code,
        business_unit,
        date,
        sum(saas_revenue_usd) as saas_revenue_usd,
        sum(revenue_in_usd) as revenue_usd
    from revenues
    group by 1, 2, 3, 4, 5
),

-- spine ranges -----------------------------
core_entities_range as (
    select
        organization_id,
        primary_product_code,
        business_unit,
        min(reporting_month) as start_month,
        date_trunc('month', current_date) as end_month
    from tracked_ctes_unioned
    group by 1, 2, 3
),

revenue_range as ( -- get start and end dates
    select
        organization_id,
        business_unit,
        primary_product_code,
        min(date) as start_date,
        min(iff(new_revenue_type = 'SaaS Subscription', date, null)) as start_date_saas_product,
        max(iff(new_revenue_type = 'SaaS Subscription', date, null)) as end_date_saas_product
    from revenues
    group by 1, 2, 3
),

-- combined spine -----------------------------
date_base as ( -- import month values for date spine
    select
        distinct date_trunc(month, date) as date
    from {{ ref('int_date') }}
    where date <= current_date()
),

core_entities_start_end_dates as (
    select
        organization_id,
        min(start_month) as start_date_saas_organization,
        max(end_month) as end_date_saas_organization
    from core_entities_range
    group by organization_id
),

core_entities_spine as (
    select
        id.date as reporting_month,
        start_end_dates.start_date_saas_organization,
        start_end_dates.end_date_saas_organization,
        cer.organization_id,
        cer.primary_product_code,
        cer.business_unit,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'cer.organization_id', 'cer.business_unit', 'cer.primary_product_code']) }} as unique_key
    from date_base as id
    join core_entities_range as cer
        on id.date between cer.start_month and cer.end_month
    join core_entities_start_end_dates as start_end_dates
        on start_end_dates.organization_id = cer.organization_id
),

revenue_start_end_dates as (
    select
        organization_id,
        min(start_date_saas_product) as start_date_saas_organization,
        max(end_date_saas_product) as end_date_saas_organization
    from revenue_range
    group by organization_id
),

revenue_spine as (
    select
        d.date as reporting_month,
        start_end_dates.start_date_saas_organization,
        start_end_dates.end_date_saas_organization,
        rr.organization_id,
        rr.primary_product_code,
        rr.business_unit,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'rr.organization_id', 'rr.business_unit', 'rr.primary_product_code']) }} as unique_key
    from date_base as d
    inner join revenue_range as rr
        on d.date between rr.start_date and date_trunc('month', current_date)
    inner join revenue_start_end_dates as start_end_dates
        on rr.organization_id = start_end_dates.organization_id
    where rr.primary_product_code not in ('ic', 'cor', 'eor', 'gp', 'peo', 'usp')
),

combined_spine as (
    select *
    from core_entities_spine
    union all
    select *
    from revenue_spine
),

-- enrichment -----------------------------
revenue_base as (
    select
        spine.unique_key,
        spine.reporting_month as date,
        spine.start_date_saas_organization,
        spine.end_date_saas_organization,
        spine.organization_id,
        spine.primary_product_code,
        spine.business_unit,
        rm.saas_revenue_usd,
        rm.revenue_usd,
        coalesce(tcu.is_retained_start_of_month, false) as is_org_retained_start_of_month,
        coalesce(tcu.is_retained_end_of_month, false) as is_org_retained_end_of_month
    from combined_spine as spine
    left join revenue_metrics_monthly as rm
        on spine.unique_key = rm.rmm_unique_key
    left join tracked_ctes_unioned as tcu
        on spine.unique_key = tcu.c_unique_key
),

activity_base_with_lag as ( -- create support fields for revenue activity
    select
        *,
        sum(saas_revenue_usd)
            over (
                partition by organization_id, business_unit, primary_product_code order by date asc rows between unbounded preceding and 1 preceding
            )
        is not null as had_saas_revenue_usd, -- indicating whether the org had saas revenue for particular product prior to the analyzed month
        lag(saas_revenue_usd, 1)
            over (partition by organization_id, business_unit, primary_product_code order by date asc)
            as prev_saas_revenue_usd_1mth, -- the amount of saas revenue per org and product in previous 1 month
        lag(saas_revenue_usd, 2)
            over (partition by organization_id, business_unit, primary_product_code order by date asc)
            as prev_saas_revenue_usd_2mth, -- the amount of saas revenue per org and product 2 months ago
        coalesce(date = date_trunc('month', current_date), false) as is_current_month,
        (saas_revenue_usd is not null) as has_saas_revenue_usd, -- the org has saas revenue for a particular product in the analyzed month
        (prev_saas_revenue_usd_1mth is not null) as has_prev_saas_revenue_usd_1mth, -- the org has saas revenue for a particular product in the previous 1 month
        (prev_saas_revenue_usd_2mth is not null) as has_prev_saas_revenue_usd_2mth, -- the org has saas revenue for a particular product 2 months ago
        (max(revenue_usd) over (partition by organization_id) < 500) as is_org_under_500_usd -- we'd like to have a way to exclude orgs which have not generated more than 500 USD in a signle month (relevant for churn)
    from revenue_base
),

revenue_activity_status as ( -- create the revenue activity per product and revenue org status 
    select
        *,
        primary_product_code in ('ic', 'usp', 'eor', 'gp', 'peo', 'cor') as is_tracked_by_activity,
        -- Now that we have activity data (contracts + legal entities), we can detect churn earlier
        case
            when date < start_date_saas_organization then 'pre_saas'
            when date = start_date_saas_organization then 'new_business'
            when date > dateadd('month', 2, end_date_saas_organization) then 'post_churn'
            else 'existing_business'
        end as organization_revenue_status, -- this definition is on org level -- todo: to be moved to revenue model as it has no relevance for retention
        case
            -- the organization has not generated saas revenue yet, but has other revenue
            when 
                not had_saas_revenue_usd
                and not has_saas_revenue_usd
                then 'pre_saas'
            -- first saas revenue for this product
            when 
                not had_saas_revenue_usd
                and has_saas_revenue_usd 
                then 'new_business'
            -- first month without revenue for this product
            when
                not has_saas_revenue_usd
                and has_prev_saas_revenue_usd_1mth
                then 'at_risk'
            -- do not mark as churn yet until the month is not over
            when 
                not has_saas_revenue_usd
                and not has_prev_saas_revenue_usd_1mth
                and has_prev_saas_revenue_usd_2mth
                and is_current_month
                then 'at_risk'
            when
                is_org_retained_start_of_month
                and not is_org_retained_end_of_month
                and primary_product_code in ('usp', 'eor', 'gp', 'peo', 'ic', 'cor')
                and date < date_trunc('month', current_date - interval '1 month')
                then 'churn'
            -- second month without revenue for this product
            when 
                not has_saas_revenue_usd
                and not has_prev_saas_revenue_usd_1mth
                and has_prev_saas_revenue_usd_2mth 
                and (
                    not is_tracked_by_activity
                    or (
                        is_tracked_by_activity
                        and date = date_trunc('month', current_date - interval '1 month')
                    )
                )
                then 'churn'
            -- more than 2 months without revenue for this product
            when
                not has_saas_revenue_usd
                and not has_prev_saas_revenue_usd_1mth
                and not has_prev_saas_revenue_usd_2mth
                and not is_tracked_by_activity
                then 'churned'
            -- more than 2 months without revenue for this product
            when 
                not is_org_retained_start_of_month
                and not is_org_retained_end_of_month
                and is_tracked_by_activity
                then 'churned'
            -- no change in the amount of revenue from prev month for this product
            when
                saas_revenue_usd = prev_saas_revenue_usd_1mth
                then 'flat'
            -- higher revenue than prev month for this product
            when
                saas_revenue_usd > prev_saas_revenue_usd_1mth
                then 'price_up'
            -- lower revenue than prev month for this product
            when
                saas_revenue_usd < prev_saas_revenue_usd_1mth
                then 'price_down'
            -- the organization returns after being churned for that product
            when
                has_saas_revenue_usd = true
                and not has_prev_saas_revenue_usd_1mth
                and not has_prev_saas_revenue_usd_2mth
                then 'win_back'
            -- the organization returns from 'at risk' for that product
            when
                has_saas_revenue_usd
                and not has_prev_saas_revenue_usd_1mth
                and has_prev_saas_revenue_usd_2mth
                and not is_tracked_by_activity
                then 'return'
            when
                not is_org_retained_start_of_month
                and is_org_retained_end_of_month
                and is_tracked_by_activity
                then 'return'
        end as saas_revenue_activity_type
    from activity_base_with_lag
),

enriched_revenue_product as ( -- create lags for nrr and churn
    select
        *,
        lag(saas_revenue_usd, 12, null)
            over (partition by organization_id, business_unit, primary_product_code order by date asc)
            as saas_revenue_usd_12m,
        coalesce(saas_revenue_usd, 0) as saas_revenue_usd_0m,
        lag(revenue_usd, 12, null)
            over (partition by organization_id, business_unit, primary_product_code order by date asc)
            as revenue_usd_12m,
        coalesce(revenue_usd, 0) as revenue_usd_0m,
        lag(saas_revenue_activity_type, 12)
            over (partition by organization_id, business_unit, primary_product_code order by date asc)
            as prev_saas_revenue_activity_type_12m,
        abs(saas_revenue_usd_0m - coalesce(prev_saas_revenue_usd_1mth, iff(is_current_month, prev_saas_revenue_usd_2mth, 0), 0)) as saas_rev_diff,
        saas_revenue_activity_type = 'churn' as is_product_churning_end_of_month, -- churning at the end of the analyzed month
        saas_revenue_activity_type in ('churn', 'churned') as is_product_churned_end_of_month, -- churned at the end of the month
        saas_revenue_activity_type not in ('pre_saas', 'churned', 'win_back') as is_product_active_start_of_month, -- active at the start of the month
        saas_revenue_activity_type not in ('pre_saas', 'churned', 'churn') as is_product_active_end_of_month,  -- active at the end of the month
        coalesce(prev_saas_revenue_activity_type_12m not in ('pre_saas', 'churned'), false) as was_product_active_12m, -- active 12 months ago
        count_if(saas_revenue_activity_type != 'churned') over (partition by organization_id, business_unit, primary_product_code order by date asc rows between 1 following and 12 following) = 0 as is_definitive_churn, -- remained churned for the next 12 months
        count_if(saas_revenue_activity_type = 'win_back') over (partition by organization_id, business_unit, primary_product_code order by date asc rows between 1 following and 12 following) > 0 as is_won_back_within_next_12m -- won back in the next 12 months after churn

    from revenue_activity_status

),

final as (
    select
        -- IDs
        unique_key,
        organization_id,

        -- Dates
        date as reporting_month,

        -- Strings
        business_unit,
        primary_product_code,
        organization_revenue_status,
        saas_revenue_activity_type,

        -- Numerics
        -- Activity Type
        {% set saas_activity_type = ["new_business", "flat", "price_up", "price_down", "at_risk", "return", "churn", "win_back"] %}
        {% for type in saas_activity_type %}

            iff(saas_revenue_activity_type = '{{ type }}', 1, 0) as products_{{ type }}_mom,

            {% if not loop.last %} {% endif %}
        {% endfor %}

        -- Revenue
        saas_revenue_usd_12m,
        iff(saas_revenue_usd_12m is not null, saas_revenue_usd_0m, null) as saas_revenue_usd_0m, -- consider only when there is a window of 12 months
        iff(saas_revenue_usd_12m is not null, least(saas_revenue_usd_0m, saas_revenue_usd_12m), null) as least_saas_revenue_usd_0m_12m, -- consider only when there is a window of 12 months
        revenue_usd_12m,
        iff(revenue_usd_12m is not null, revenue_usd_0m, null) as revenue_usd_0m, -- consider only when there is a window of 12 months
        iff(revenue_usd_12m is not null, least(revenue_usd_0m, revenue_usd_12m), null) as least_revenue_usd_0m_12m, -- consider only when there is a window of 12 months
        saas_revenue_usd,
        revenue_usd,
        prev_saas_revenue_usd_1mth,

        -- MRR
        iff(
            saas_revenue_usd_12m is not null and is_product_churned_end_of_month = false,
            greatest(coalesce(saas_revenue_usd_12m, 0), coalesce(saas_revenue_usd_0m, 0)) - coalesce(saas_revenue_usd_12m, 0),
            0
        ) as mrr_expanded_yoy,
        iff(
            saas_revenue_usd_12m is not null and is_product_churned_end_of_month = true,
            coalesce(saas_revenue_usd_12m, 0),
            0
        ) as mrr_churned_yoy,
        iff(
            saas_revenue_usd_12m is not null and is_product_churned_end_of_month = false,
            coalesce(saas_revenue_usd_12m, 0) - coalesce(saas_revenue_usd_0m, 0) + mrr_expanded_yoy - mrr_churned_yoy,
            0
        ) as mrr_contracted_yoy,

        iff(saas_revenue_activity_type = 'new_business', saas_rev_diff, 0) as mrr_new_mom,
        iff(saas_revenue_activity_type = 'price_up', saas_rev_diff, 0) as mrr_expanded_mom,
        iff(saas_revenue_activity_type = 'price_down', saas_rev_diff, 0) as mrr_contracted_mom,
        iff(saas_revenue_activity_type = 'at_risk', saas_rev_diff, 0) as mrr_at_risk_mom,
        iff(saas_revenue_activity_type = 'return', saas_revenue_usd, 0) as mrr_returned_mom,
        iff(saas_revenue_activity_type = 'win_back', saas_revenue_usd, 0) as mrr_won_back_mom,
        iff(saas_revenue_activity_type in ('churn', 'churned'), saas_rev_diff, 0) as mrr_churned_mom,

        -- NRR and Churn Base Metrics
        count_if(is_product_churning_end_of_month = true) as products_churning_end_of_month,
        count_if(is_product_active_start_of_month = true) as products_active_start_of_month,
        count_if(was_product_active_12m = true and is_product_churned_end_of_month = true) as products_churned_end_of_month_after_active_12m,
        count_if(was_product_active_12m = true) as products_active_12m,
        count_if(is_product_churning_end_of_month = true and is_definitive_churn = true) as products_churned_in_next_12m,
        count_if(is_product_churning_end_of_month = true and is_won_back_within_next_12m = true) as products_won_back_in_next_12m,
        /*
         * Introducing additional churn metrics focused on customers who have spent $500 at least once (thus excluding self-service and small IC customers).
         * These metrics are crucial for reporting churn ratios to C-Level and for company-wide ratio analysis.
         * Including all values (without excluding customers below $500) is important for detailed churn analysis across organizational, product, on operational levels.
         */
        count_if(is_product_churning_end_of_month = true and is_org_under_500_usd = false) as products_churning_end_of_month_orgs_above_500_usd,
        count_if(is_product_active_start_of_month = true and is_org_under_500_usd = false) as products_active_start_of_month_orgs_above_500_usd,
        count_if(was_product_active_12m = true and is_product_churned_end_of_month = true and is_org_under_500_usd = false)
            as products_churned_end_of_month_after_active_12m_orgs_above_500_usd,
        count_if(was_product_active_12m = true and is_org_under_500_usd = false) as products_active_12m_orgs_above_500_usd,
        count_if(is_product_churning_end_of_month = true and is_definitive_churn = true and is_org_under_500_usd = false)
            as products_churned_in_next_12m_orgs_above_500_usd,
        count_if(is_product_churning_end_of_month = true and is_won_back_within_next_12m = true and is_org_under_500_usd = false)
            as products_won_back_in_next_12m_orgs_above_500_usd
    from enriched_revenue_product
    group by all
)

select *
from final
