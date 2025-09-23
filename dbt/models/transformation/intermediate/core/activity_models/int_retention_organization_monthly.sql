-- int_retention_organization_monthly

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

revenues as ( -- get all revenues records
    select
        date_trunc(month, revenue_date) as date,
        round(organization_id, 0)::text as organization_id,
        new_revenue_type,
        iff(
            new_revenue_type = 'SaaS Subscription'
            and new_revenue_stream != 'Health and Safety Training Fee',
            revenue_in_usd,
            null
        ) as saas_revenue_usd,
        revenue_in_usd,
        primary_product_code
    from {{ ref('fact_revenues_base') }}
    where
        revenue_date is not null
        and revenue_date <= current_date()
        and organization_id is not null -- manual revenue streams cannot be reflected correctly in NRR
),

revenue_metrics_monthly as ( -- group by month and list key revenue KPIs at org level
    select
        organization_id,
        date,
        sum(saas_revenue_usd) as saas_revenue_usd,
        sum(revenue_in_usd) as revenue_usd,
        sum(case
            when primary_product_code not in ('no_primary_product_attributed', 'lp', 'pyg')
                then saas_revenue_usd
        end) as saas_revenue_core_products_usd,
        count(distinct case
            when primary_product_code not in ('no_primary_product_attributed', 'lp', 'pyg')
                then primary_product_code
        end) as num_saas_core_primary_products
    from revenues
    group by all
),

revenue_org_ranges as ( -- get start and end dates
    select
        organization_id,
        min(date) as start_date,
        min(iff(new_revenue_type = 'SaaS Subscription', date, null)) as start_date_saas_organization,
        max(iff(new_revenue_type = 'SaaS Subscription', date, null)) as end_date_saas_organization
    from revenues
    group by all
),

revenue_org_date_spine as ( -- create spine using start and end dates for each org
    select
        d.date,
        ror.start_date_saas_organization,
        ror.end_date_saas_organization,
        ror.organization_id
    from
        date_base as d
        inner join revenue_org_ranges as ror
            on d.date between ror.start_date and date_trunc('month', current_date)
),

revenue_base as ( -- combine date spine and key revenue metrics at organization level
    select
        {{ dbt_utils.generate_surrogate_key(['rods.date', 'rods.organization_id']) }} as unique_key,
        rods.date,
        rods.start_date_saas_organization,
        rods.end_date_saas_organization,
        rods.organization_id,
        rmd.saas_revenue_usd,
        rmd.revenue_usd,
        rmd.saas_revenue_core_products_usd,
        rmd.num_saas_core_primary_products
    from
        revenue_org_date_spine as rods
        left join revenue_metrics_monthly as rmd
            on
                rods.date = rmd.date
                and rods.organization_id = rmd.organization_id
),

activity_base_with_lag as ( -- create support fields for revenue activity
    select
        *,
        sum(saas_revenue_usd) over (
            partition by organization_id
            order by date asc
            rows between unbounded preceding and 1 preceding
        ) is not null as had_saas_revenue_usd, -- indicating whether the org had saas revenue prior to the analyzed month
        lag(saas_revenue_usd, 1) over (
            partition by organization_id
            order by date asc
        ) as prev_saas_revenue_usd_1mth, -- the amount of saas revenue per org 1 month ago
        lag(saas_revenue_usd, 2) over (
            partition by organization_id
            order by date asc
        ) as prev_saas_revenue_usd_2mth, -- the amount of saas revenue per org 2 months ago
        coalesce(date = date_trunc('month', current_date), false) as is_current_month,
        (saas_revenue_usd is not null) as has_saas_revenue_usd, -- the org has saas revenue in the analyzed month
        (prev_saas_revenue_usd_1mth is not null) as has_prev_saas_revenue_usd_1mth, -- the org has saas revenue 1 month ago
        (prev_saas_revenue_usd_2mth is not null) as has_prev_saas_revenue_usd_2mth, -- the org has saas revenue 2 months ago
        (max(revenue_usd) over (partition by organization_id) < 500) as is_under_500_usd -- we'd like to have a way to exclude orgs which have not generated more than 500 USD in a signle month (relevant for churn)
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
            -- the organization has not generated saas revenue yet, but has other revenue
            when
                not had_saas_revenue_usd
                and not has_saas_revenue_usd
                then 'pre_saas'
            -- first saas revenue for this org
            when
                not had_saas_revenue_usd
                and has_saas_revenue_usd
                then 'new_business'
            -- more than 2 months without revenue for this org
            when
                had_saas_revenue_usd
                and not has_saas_revenue_usd
                and not has_prev_saas_revenue_usd_1mth
                and not has_prev_saas_revenue_usd_2mth
                then 'churned'
            -- do not mark as churn yet until the month is not over
            when
                had_saas_revenue_usd
                and not has_saas_revenue_usd
                and not has_prev_saas_revenue_usd_1mth
                and has_prev_saas_revenue_usd_2mth
                and is_current_month
                then 'at_risk'
            -- second month without revenue for this org
            when
                had_saas_revenue_usd
                and not has_saas_revenue_usd
                and not has_prev_saas_revenue_usd_1mth
                and has_prev_saas_revenue_usd_2mth
                and not is_current_month
                then 'churn'
            -- first month without revenue for this org
            when
                had_saas_revenue_usd
                and not has_saas_revenue_usd
                and has_prev_saas_revenue_usd_1mth
                then 'at_risk'
            -- the organization returns after being churned
            when
                had_saas_revenue_usd
                and has_saas_revenue_usd
                and not has_prev_saas_revenue_usd_1mth
                and not has_prev_saas_revenue_usd_2mth
                then 'win_back'
            -- the organization returns from 'at risk'
            when
                had_saas_revenue_usd
                and has_saas_revenue_usd
                and not has_prev_saas_revenue_usd_1mth
                and has_prev_saas_revenue_usd_2mth
                then 'return'
            -- no change in the amount of revenue from prev month for this org
            when
                had_saas_revenue_usd
                and has_saas_revenue_usd
                and has_prev_saas_revenue_usd_1mth
                and (
                    has_prev_saas_revenue_usd_2mth
                    or not has_prev_saas_revenue_usd_2mth
                )
                and saas_revenue_usd = prev_saas_revenue_usd_1mth
                then 'flat'
            -- higher revenue than prev month for this org
            when
                had_saas_revenue_usd
                and has_saas_revenue_usd
                and has_prev_saas_revenue_usd_1mth
                and (
                    has_prev_saas_revenue_usd_2mth
                    or not has_prev_saas_revenue_usd_2mth
                )
                and saas_revenue_usd > prev_saas_revenue_usd_1mth
                then 'price_up'
            -- lower revenue than prev month for this org
            when
                had_saas_revenue_usd
                and has_saas_revenue_usd
                and has_prev_saas_revenue_usd_1mth
                and (
                    has_prev_saas_revenue_usd_2mth
                    or not has_prev_saas_revenue_usd_2mth
                )
                and saas_revenue_usd < prev_saas_revenue_usd_1mth
                then 'price_down'
        end as saas_revenue_activity_type
    from activity_base_with_lag
),

new_product_revenues as (
    select
        reporting_month,
        organization_id,
        sum(iff(prev_saas_revenue_usd_1mth is null and saas_revenue_usd > 0, saas_revenue_usd, 0)) as mom_new_products_saas_revenue_usd_0m,
        sum(iff(saas_revenue_usd_12m is null and saas_revenue_usd > 0, saas_revenue_usd, 0)) as yoy_new_products_saas_revenue_usd_0m,
        sum(iff(revenue_usd_12m is null and revenue_usd > 0, revenue_usd, 0)) as new_products_revenue_usd_0m
    from {{ ref('int_retention_organization_product_monthly') }}
    where primary_product_code != 'no_primary_product_attributed'
    group by all
),

enriched_revenue_org as ( -- create lags for nrr and churn
    select
        ras.*,
        npr.mom_new_products_saas_revenue_usd_0m,
        npr.yoy_new_products_saas_revenue_usd_0m,
        npr.new_products_revenue_usd_0m,

        lag(ras.saas_revenue_usd, 12, null) over (
            partition by ras.organization_id
            order by ras.date asc
        ) as saas_revenue_usd_12m,
        coalesce(ras.saas_revenue_usd, 0) as saas_revenue_usd_0m,
        lag(ras.revenue_usd, 12, null) over (
            partition by ras.organization_id
            order by ras.date asc
        ) as revenue_usd_12m,
        coalesce(ras.revenue_usd, 0) as revenue_usd_0m,
        lag(ras.saas_revenue_activity_type, 12) over (
            partition by ras.organization_id
            order by ras.date asc
        ) as prev_saas_revenue_activity_type_12m,
        lag(ras.saas_revenue_core_products_usd, 12, null) over (
            partition by ras.organization_id
            order by ras.date asc
        ) as saas_revenue_core_products_usd_12m,
        coalesce(ras.saas_revenue_core_products_usd, 0) as saas_revenue_core_products_usd_0m,
        lag(ras.num_saas_core_primary_products, 12, null) over (
            partition by ras.organization_id
            order by ras.date asc
        ) as num_saas_core_primary_products_12m,
        coalesce(ras.num_saas_core_primary_products, 0) as num_saas_core_primary_products_0m,

        abs(
            coalesce(ras.saas_revenue_usd, 0)
            - coalesce(
                ras.prev_saas_revenue_usd_1mth,
                iff(ras.is_current_month, ras.prev_saas_revenue_usd_2mth, 0),
                0
            )
        ) as saas_rev_diff,

        ras.saas_revenue_activity_type = 'churn' as is_churning_end_of_month, -- churning at the end of the analyzed month
        ras.saas_revenue_activity_type in ('churn', 'churned') as is_churned_end_of_month, -- churned at the end of the month
        ras.saas_revenue_activity_type not in ('pre_saas', 'churned', 'win_back') as is_active_start_of_month,  -- active at the start of the month
        ras.saas_revenue_activity_type not in ('pre_saas', 'churned', 'churn') as is_active_end_of_month,  -- active at the end of the month
        coalesce(prev_saas_revenue_activity_type_12m not in ('pre_saas', 'churned'), false) as was_active_12m, -- active 12 months ago
        -- remained churned for the next 12 months
        count_if(ras.saas_revenue_activity_type != 'churned') over (
            partition by ras.organization_id
            order by ras.date asc
            rows between 1 following and 12 following
        ) = 0 as is_definitive_churn,
        -- won back in the next 12 months after churn
        count_if(ras.saas_revenue_activity_type = 'win_back') over (
            partition by ras.organization_id
            order by ras.date asc
            rows between 1 following and 12 following
        ) > 0 as is_won_back_within_next_12m

    from revenue_activity_status as ras
        left join new_product_revenues as npr
            on
                ras.organization_id = npr.organization_id
                and ras.date = npr.reporting_month
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['date', 'organization_id']) }} as unique_key,
        organization_id,

        -- Dates
        date as reporting_month,

        -- Strings
        organization_revenue_status,
        saas_revenue_activity_type,

        -- Booleans
        is_churning_end_of_month,
        is_churned_end_of_month,
        is_active_start_of_month,
        is_active_end_of_month,
        was_active_12m = true and is_churned_end_of_month = true as is_churned_end_of_month_after_active_12m,
        was_active_12m,
        is_churning_end_of_month = true and is_definitive_churn = true as is_churned_in_next_12m,
        is_churning_end_of_month = true and is_won_back_within_next_12m = true as is_won_back_in_next_12m,

        -- Above $500
        /*
         * Introducing additional churn metrics focused on customers who have spent $500 at least once (thus excluding self-service and small IC customers).
         * These metrics are crucial for reporting churn ratios to C-Level and for company-wide ratio analysis.
         * Including all values (without excluding customers below $500) is important for detailed churn analysis across organizational, product, on operational levels.
         */
        is_under_500_usd,
        (is_churning_end_of_month = true and is_under_500_usd = false) as is_churning_end_of_month_org_above_500_usd,
        (is_active_start_of_month = true and is_under_500_usd = false) as is_active_start_of_month_org_above_500_usd,
        (was_active_12m = true and is_churned_end_of_month = true and is_under_500_usd = false)
            as is_churned_end_of_month_after_active_12m_org_above_500_usd,
        (was_active_12m = true and is_under_500_usd = false) as was_active_12m_org_above_500_usd,
        (is_churning_end_of_month = true and is_definitive_churn = true and is_under_500_usd = false) as is_churned_in_next_12m_org_above_500_usd,
        (is_churning_end_of_month = true and is_won_back_within_next_12m = true and is_under_500_usd = false)
            as is_won_back_in_next_12m_org_above_500_usd,

        -- Numerics
        -- Activity Type
        {% set saas_activity_type = ["new_business", "flat", "price_up", "price_down", "at_risk", "return", "churn", "win_back"] %}
        {% for type in saas_activity_type %}

            iff(saas_revenue_activity_type = '{{ type }}', 1, 0) as orgs_{{ type }}_mom,

            {% if not loop.last %} {% endif %}
        {% endfor %}
        num_saas_core_primary_products_12m,
        iff(num_saas_core_primary_products_12m is not null, num_saas_core_primary_products_0m, null) as num_saas_core_primary_products_0m, -- consider only when there is a window of 12 months

        -- Revenue
        saas_revenue_usd_12m,
        iff(saas_revenue_usd_12m is not null, saas_revenue_usd_0m, null) as saas_revenue_usd_0m, -- consider only when there is a window of 12 months
        iff(saas_revenue_usd_12m is not null, least(saas_revenue_usd_0m, saas_revenue_usd_12m), null) as least_saas_revenue_usd_0m_12m, -- consider only when there is a window of 12 months
        revenue_usd_12m,
        iff(revenue_usd_12m is not null, revenue_usd_0m, null) as revenue_usd_0m, -- consider only when there is a window of 12 months
        iff(revenue_usd_12m is not null, least(revenue_usd_0m, revenue_usd_12m), null) as least_revenue_usd_0m_12m, -- consider only when there is a window of 12 months
        saas_revenue_core_products_usd_12m,
        iff(saas_revenue_core_products_usd_12m is not null, saas_revenue_core_products_usd_0m, null) as saas_revenue_core_products_usd_0m, -- consider only when there is a window of 12 months

        saas_revenue_usd,
        revenue_usd,

        -- MRR
        iff(
            saas_revenue_usd_12m is not null and is_churned_end_of_month = false,
            greatest(coalesce(saas_revenue_usd_12m, 0), coalesce(saas_revenue_usd_0m, 0) - coalesce(yoy_new_products_saas_revenue_usd_0m, 0))
            - coalesce(saas_revenue_usd_12m, 0),
            0
        ) as mrr_expanded_yoy,
        iff(
            saas_revenue_usd_12m is not null and is_churned_end_of_month = false,
            coalesce(yoy_new_products_saas_revenue_usd_0m, 0),
            0
        ) as mrr_cross_sell_yoy,
        iff(
            saas_revenue_usd_12m is not null and is_churned_end_of_month = true,
            coalesce(saas_revenue_usd_12m, 0),
            0
        ) as mrr_churned_yoy,
        iff(
            saas_revenue_usd_12m is not null and is_churned_end_of_month = false,
            coalesce(saas_revenue_usd_12m, 0) - coalesce(saas_revenue_usd_0m, 0) + mrr_expanded_yoy + mrr_cross_sell_yoy - mrr_churned_yoy,
            0
        ) as mrr_contracted_yoy,

        saas_rev_diff as mrr_mom,
        iff(saas_revenue_activity_type = 'new_business', saas_rev_diff, 0) as mrr_new_mom,
        iff(saas_revenue_activity_type = 'price_up', saas_rev_diff, 0) as mrr_expanded_mom,
        iff(saas_revenue_activity_type = 'price_down', saas_rev_diff, 0) as mrr_contracted_mom,
        iff(saas_revenue_activity_type = 'at_risk', saas_rev_diff, 0) as mrr_at_risk_mom,
        iff(saas_revenue_activity_type = 'return', saas_revenue_usd, 0) as mrr_returned_mom,
        iff(saas_revenue_activity_type = 'win_back', saas_revenue_usd, 0) as mrr_won_back_mom,
        iff(saas_revenue_activity_type in ('churn', 'churned'), saas_rev_diff, 0) as mrr_churned_mom,

        -- NRR and Churn Base Metrics
        count_if(is_churning_end_of_month) as orgs_churning_end_of_month,
        count_if(is_active_start_of_month) as orgs_active_start_of_month,
        count_if(is_churned_end_of_month_after_active_12m) as orgs_churned_end_of_month_after_active_12m,
        count_if(was_active_12m) as orgs_active_12m,
        count_if(is_churned_in_next_12m) as orgs_churned_in_next_12m,
        count_if(is_won_back_in_next_12m) as orgs_won_back_in_next_12m,

        count_if(is_churning_end_of_month_org_above_500_usd) as orgs_churning_end_of_month_orgs_above_500_usd,
        count_if(is_active_start_of_month_org_above_500_usd) as orgs_active_start_of_month_orgs_above_500_usd,
        count_if(is_churned_end_of_month_after_active_12m_org_above_500_usd) as orgs_churned_end_of_month_after_active_12m_orgs_above_500_usd,
        count_if(was_active_12m_org_above_500_usd) as orgs_active_12m_orgs_above_500_usd,
        count_if(is_churned_in_next_12m_org_above_500_usd) as orgs_churned_in_next_12m_orgs_above_500_usd,
        count_if(is_won_back_in_next_12m_org_above_500_usd) as orgs_won_back_in_next_12m_orgs_above_500_usd
    from enriched_revenue_org
    group by all
)

select * from final
