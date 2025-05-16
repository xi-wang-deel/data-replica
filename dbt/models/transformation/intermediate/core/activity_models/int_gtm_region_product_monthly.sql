-- int_gtm_region_product_monthly

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily']
) }}

{% set opportunity_types = ['new_logo', 'expansion', 'cross_sell'] %}

{% set horsemen = ['marketing', 'ae', 'sdr', 'partner'] %}

with date_base as ( -- import month values for date spine
    select distinct date_trunc(month, date) as date
    from {{ ref('int_date') }}
    where date <= current_date() + interval '12 months'
),

-- Import CTEs
accounts_monthly as (
    select * from {{ ref('int_accounts_region_product_monthly') }}
),

opportunities_closed as (
    select
        unique_key_wo_org,
        reporting_month,
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        sum(opportunities_closed_won) as opportunities_closed_won,
        sum(opportunities_closed) as opportunities_closed,
        sum(expected_mrr_closed_won) as expected_mrr_closed_won,
        {% for opportunity_type in opportunity_types %}
            sum(opportunities_{{ opportunity_type }}_closed) as opportunities_{{ opportunity_type }}_closed,
            sum(opportunities_{{ opportunity_type }}_closed_won) as opportunities_{{ opportunity_type }}_closed_won,
            sum(expected_mrr_{{ opportunity_type }}_closed_won) as expected_mrr_{{ opportunity_type }}_closed_won,
        {% endfor %}
        {% for horseman in horsemen %}
            sum(opportunities_{{ horseman }}_closed) as opportunities_{{ horseman }}_closed,
            sum(opportunities_{{ horseman }}_closed_won) as opportunities_{{ horseman }}_closed_won,
            sum(expected_mrr_{{ horseman }}_closed_won) as expected_mrr_{{ horseman }}_closed_won,
        {% endfor %}
        {% for opportunity_type in opportunity_types %}
            {% for horseman in horsemen %}
                sum(opportunities_{{ opportunity_type }}_{{ horseman }}_closed) as opportunities_{{ opportunity_type }}_{{ horseman }}_closed,
                sum(opportunities_{{ opportunity_type }}_{{ horseman }}_closed_won) as opportunities_{{ opportunity_type }}_{{ horseman }}_closed_won,
                sum(expected_mrr_{{ opportunity_type }}_{{ horseman }}_closed_won) as expected_mrr_{{ opportunity_type }}_{{ horseman }}_closed_won
                {% if not loop.last %}
                    ,
                {% endif %}
            {% endfor %}
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from {{ ref('int_opportunity_closed_region_product_organization_monthly') }}
    group by all
),

opportunities_sales_qualified as (
    select * from {{ ref('int_opportunity_sales_qualified_region_product_monthly') }}
),

sales_headcount as (
    select * from {{ ref('int_sales_headcount_region_monthly') }}
),

marketing_cost as (
    select * from {{ ref('int_marketing_cost_monthly') }}
),

retention_and_churn as (
    select * from {{ ref('int_retention_region_product_monthly') }}
),

targets as (
    select * from {{ ref('int_targets_region_segment_product_monthly') }}
),

sessions as (
    select
        date_trunc(month, event_date) as reporting_month,
        region,
        sub_region,
        account_owner_segment as segment,
        business_unit,
        primary_product_code,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'region', 'sub_region', 'segment', 'business_unit',
            'primary_product_code']) }} as unique_key,
        count(distinct session_id) as website_sessions,
        count(distinct case when is_user_session then session_id end) as user_sessions,
        count(distinct case when is_mobile_app_session then session_id end) as mobile_app_sessions,
        count(distinct case when has_demo_booking then session_id end) as demo_booked_sessions,
        count(distinct case when has_call_booking then session_id end) as call_booked_sessions,
        count(distinct case when has_resource_download then session_id end) as resource_download_sessions
    from {{ ref('int_sessions_daily') }}
    group by all
),

ranges_unioned as (
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from accounts_monthly
    group by all
    union all
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from opportunities_closed
    group by all
    union all
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from opportunities_sales_qualified
    group by all
    union all
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from sales_headcount
    group by all
    union all
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from marketing_cost
    group by all
    union all
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from retention_and_churn
    group by all
    union all
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from targets
    group by all
    union all
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from sessions
    group by all
),

ranges as (
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(start_date) as start_date,
        max(end_date) as end_date
    from ranges_unioned
    group by all
),

date_spine as (
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'r.region', 'r.sub_region', 'r.segment',
            'r.business_unit', 'r.primary_product_code']) }} as unique_key,
        d.date,
        r.region,
        r.sub_region,
        r.segment,
        r.business_unit,
        r.primary_product_code
    from
        date_base as d
        inner join ranges as r
            on d.date::date between r.start_date::date and r.end_date::date
),

final as (
    select
        ds.unique_key,
        ds.date as reporting_month,
        ds.region,
        ds.sub_region,
        ds.segment,
        ds.business_unit,
        ds.primary_product_code,

        -- Prospects
        am.accounts_marketing_qualified,
        am.accounts_sales_ready,
        am.accounts_sales_working,

        -- Opportunities
        osq.opportunities_sales_qualified,
        oc.opportunities_closed,
        oc.opportunities_closed_won,
        osq.expected_mrr_sales_qualified,
        oc.expected_mrr_closed_won,
        {% for opportunity_type in opportunity_types %}
            osq.opportunities_{{ opportunity_type }}_sales_qualified,
            osq.expected_mrr_{{ opportunity_type }}_sales_qualified,
            oc.opportunities_{{ opportunity_type }}_closed,
            oc.opportunities_{{ opportunity_type }}_closed_won,
            oc.expected_mrr_{{ opportunity_type }}_closed_won,
        {% endfor %}
        {% for horseman in horsemen %}
            osq.opportunities_{{ horseman }}_sales_qualified,
            osq.expected_mrr_{{ horseman }}_sales_qualified,
            oc.opportunities_{{ horseman }}_closed,
            oc.opportunities_{{ horseman }}_closed_won,
            oc.expected_mrr_{{ horseman }}_closed_won,
        {% endfor %}
        {% for opportunity_type in opportunity_types %}
            {% for horseman in horsemen %}
                osq.opportunities_{{ opportunity_type }}_{{ horseman }}_sales_qualified,
                osq.expected_mrr_{{ opportunity_type }}_{{ horseman }}_sales_qualified,
                oc.opportunities_{{ opportunity_type }}_{{ horseman }}_closed,
                oc.opportunities_{{ opportunity_type }}_{{ horseman }}_closed_won,
                oc.expected_mrr_{{ opportunity_type }}_{{ horseman }}_closed_won,
            {% endfor %}
        {% endfor %}

        -- Paid Marketing Cost
        mc.paid_marketing_cost,
        mc.paid_marketing_acquisition_cost,
        mc.paid_marketing_awareness_cost,
        mc.paid_marketing_consideration_cost,

        -- Headcount
        sh.ae_active,
        sh.gwc_active,
        sh.sdr_active,
        sh.ae_ramped,
        sh.gwc_ramped,
        sh.sdr_ramped,

        -- Retention
        rc.saas_revenue_usd_12m,
        rc.saas_revenue_usd_0m,
        rc.least_saas_revenue_usd_0m_12m,
        rc.revenue_usd_12m,
        rc.revenue_usd_0m,
        rc.least_revenue_usd_0m_12m,
        rc.products_churning_end_of_month,
        rc.products_active_start_of_month,
        rc.products_churned_end_of_month_after_active_12m,
        rc.products_active_12m,
        rc.products_churned_in_next_12m,
        rc.products_won_back_in_next_12m,
        rc.products_churning_end_of_month_orgs_above_500_usd,
        rc.products_active_start_of_month_orgs_above_500_usd,
        rc.products_churned_end_of_month_after_active_12m_orgs_above_500_usd,
        rc.products_active_12m_orgs_above_500_usd,
        rc.products_churned_in_next_12m_orgs_above_500_usd,
        rc.products_won_back_in_next_12m_orgs_above_500_usd,
        rc.mrr_expanded_yoy,
        rc.mrr_contracted_yoy,
        rc.mrr_churned_yoy,
        rc.mrr_new_mom,
        rc.mrr_expanded_mom,
        rc.mrr_contracted_mom,
        rc.mrr_at_risk_mom,
        rc.mrr_returned_mom,
        rc.mrr_won_back_mom,
        rc.mrr_churned_mom,

        -- Targets
        t.opportunities_new_logo_sales_qualified_target,
        t.expected_mrr_new_logo_target,
        t.opportunities_cross_sell_sales_qualified_target,
        t.expected_mrr_cross_sell_target,
        t.revenue_new_logo_target,
        t.organizations_new_logo_target,
        t.revenue_cross_sell_target,
        t.organizations_cross_sell_target,
        t.revenue_existing_business_target,
        t.saas_revenue_target,
        t.ae_ramped_target,
        t.outbound_sdr_ramped_target,
        t.gwc_ramped_target,
        s.website_sessions,
        s.user_sessions,
        s.mobile_app_sessions,
        s.demo_booked_sessions,
        s.call_booked_sessions,
        s.resource_download_sessions
    from
        date_spine as ds
        left join accounts_monthly as am
            on ds.unique_key = am.unique_key
        left join opportunities_sales_qualified as osq
            on ds.unique_key = osq.unique_key
        left join opportunities_closed as oc
            on ds.unique_key = oc.unique_key_wo_org
        left join sales_headcount as sh
            on ds.unique_key = sh.unique_key
        left join marketing_cost as mc
            on ds.unique_key = mc.unique_key
        left join retention_and_churn as rc
            on ds.unique_key = rc.unique_key
        left join targets as t
            on ds.unique_key = t.unique_key
        left join sessions as s
            on ds.unique_key = s.unique_key
)

select * from final
