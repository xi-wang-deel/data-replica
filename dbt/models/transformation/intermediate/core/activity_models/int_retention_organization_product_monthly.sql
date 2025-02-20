-- int_retention_organization_product_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import month values for date spine
    select distinct date_trunc(month, date) as date
    from {{ ref('int_date') }}
    where date <= current_date()
),

revenues as ( -- get all revenues records -- todo: move the definitions and transformations upstream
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
        iff(new_revenue_type = 'SaaS Subscription', revenue_in_usd, null) as saas_revenue_usd,
        revenue_in_usd
    from {{ ref('fact_revenues_base') }}
    where
        revenue_date is not null
        and revenue_date <= current_date()
        and organization_id is not null -- manual revenue streams cannot be reflected correctly in NRR
),

revenue_metrics_monthly as ( -- group by month and list key revenue KPIs at org level
    select
        organization_id,
        business_unit,
        primary_product_code,
        date,
        sum(saas_revenue_usd) as saas_revenue_usd,
        sum(revenue_in_usd) as revenue_usd
    from revenues
    group by all
),

revenue_org_ranges as ( -- get start and end dates
    select
        organization_id,
        business_unit,
        primary_product_code,
        min(date) as start_date,
        min(iff(new_revenue_type = 'SaaS Subscription', date, null)) as start_date_saas_product,
        max(iff(new_revenue_type = 'SaaS Subscription', date, null)) as end_date_saas_product
    from revenues
    group by all
),

revenue_org_date_spine as ( -- create spine using start and end dates for each org
    select
        d.date,
        min(ror.start_date_saas_product) over (partition by ror.organization_id) as start_date_saas_organization,
        max(ror.end_date_saas_product) over (partition by ror.organization_id) as end_date_saas_organization,
        ror.organization_id,
        ror.business_unit,
        ror.primary_product_code
    from
        date_base as d
        inner join revenue_org_ranges as ror
            on d.date between ror.start_date and date_trunc('month', current_date)
),

revenue_base as ( -- combine date spine and key revenue metrics at organization level
    select
        {{ dbt_utils.generate_surrogate_key(['rods.date', 'rods.organization_id', 'rods.business_unit', 'rods.primary_product_code']) }}
            as unique_key,
        rods.date,
        rods.start_date_saas_organization,
        rods.end_date_saas_organization,
        rods.organization_id,
        rods.business_unit,
        rods.primary_product_code,
        rmd.saas_revenue_usd as saas_revenue_usd,
        rmd.revenue_usd as revenue_usd
    from
        revenue_org_date_spine as rods
        left join revenue_metrics_monthly as rmd
            on
                rods.date = rmd.date
                and rods.organization_id = rmd.organization_id
                and rods.business_unit = rmd.business_unit
                and rods.primary_product_code = rmd.primary_product_code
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
        date = date_trunc('month', current_date) as is_current_month,
        (saas_revenue_usd is not null) as has_saas_revenue_usd, -- the org has saas revenue for a particular product in the analyzed month
        (prev_saas_revenue_usd_1mth is not null) as has_prev_saas_revenue_usd_1mth, -- the org has saas revenue for a particular product in the previous 1 month
        (prev_saas_revenue_usd_2mth is not null) as has_prev_saas_revenue_usd_2mth, -- the org has saas revenue for a particular product 2 months ago
        (max(revenue_usd) over (partition by organization_id) < 500) as is_org_under_500_usd -- we'd like to have a way to exclude orgs which have not generated more than 500 USD in a signle month (relevant for churn)
    from revenue_base
),

revenue_activity_status as ( -- create the revenue activity per product and revenue org status 
    select
        *,
        case
            when date < start_date_saas_organization then 'pre_saas'
            when date = start_date_saas_organization then 'new_business'
            when date > dateadd('month', 2, end_date_saas_organization) then 'post_churn'
            else 'existing_business'
        end as organization_revenue_status, -- this definition is on org level -- todo: to be moved to revenue model as it has no relevance for retention
        case
            when had_saas_revenue_usd = false and has_saas_revenue_usd = false then 'pre_saas' -- the organization has not generated saas revenue yet, but has other revenue
            when had_saas_revenue_usd = false and has_saas_revenue_usd = true then 'new_business' -- first saas revenue for this product
            when has_saas_revenue_usd = false and has_prev_saas_revenue_usd_1mth = true then 'at_risk' -- first month without revenue for this product
            when has_saas_revenue_usd = false and has_prev_saas_revenue_usd_1mth = false and has_prev_saas_revenue_usd_2mth = true and is_current_month = true then 'at_risk' -- do not mark as churn yet until the month is not over
            when has_saas_revenue_usd = false and has_prev_saas_revenue_usd_1mth = false and has_prev_saas_revenue_usd_2mth = true then 'churn' -- second month without revenue for this product
            when has_saas_revenue_usd = false and has_prev_saas_revenue_usd_1mth = false and has_prev_saas_revenue_usd_2mth = false then 'churned' -- more than 2 months without revenue for this product
            when saas_revenue_usd = prev_saas_revenue_usd_1mth then 'flat' -- no change in the amount of revenue from prev month for this product
            when saas_revenue_usd > prev_saas_revenue_usd_1mth then 'price_up' -- higher revenue than prev month for this product
            when saas_revenue_usd < prev_saas_revenue_usd_1mth then 'price_down' -- lower revenue than prev month for this product
            when has_saas_revenue_usd = true and has_prev_saas_revenue_usd_1mth = false and has_prev_saas_revenue_usd_2mth = false then 'win_back' -- the organization returns after being churned for that product
            when has_saas_revenue_usd = true and has_prev_saas_revenue_usd_1mth = false and has_prev_saas_revenue_usd_2mth = true then 'return' -- the organization returns from 'at risk' for that product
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

        abs(saas_revenue_usd_0m - coalesce(prev_saas_revenue_usd_1mth, prev_saas_revenue_usd_2mth, 0)) as saas_rev_diff,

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
        iff(saas_revenue_activity_type = 'win_back', saas_rev_diff, 0) as mrr_won_back_mom,
        iff(saas_revenue_activity_type = 'churn', saas_rev_diff, 0) as mrr_churned_mom,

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
