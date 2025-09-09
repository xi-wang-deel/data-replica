-- fact_organization_monthly.sql

{{
  config(
    materialized = 'incremental',
    transient = false,
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'core',
    unique_key = 'unique_key',
    incremental_strategy = 'delete+insert',
    on_schema_change = 'sync_all_columns',
    tags = ['daily', 'core', 'weekly_full_refresh']
  )
}}

/*  The macro below is for our incremental modeling for core models.
    Using the tag = 'weekly_full_refresh', we execute a full refresh twice a week.
    On a daily schedule, we execute an incremental build using the lookback date value on each importing CTE to reduce the volume of records for joins and transformations.
    This lookback value is captured in the `date_query` value below.
    During the execution of the model, we will log the date value for reference. */

{%- if execute and is_incremental() -%}
    {%- set date_query -%} -- noqa
        select date_trunc(month, max(reporting_month))::date - interval '1 month' from {{ this }} -- noqa
    {% endset %}
    {%- set date_result = run_query(date_query) -%}
    {%- set max_date = date_result.columns[0].values()[0] -%} -- noqa

    {{ log("Utilizing incremental materialization with date filtering.", True) }} -- noqa
    {{ log("Date Filter Value: " ~ max_date, True) }} -- noqa
{% elif execute %} -- noqa
    {{ log("Running as table materialization.", True) }} -- noqa
{% endif %} -- noqa

{% set opportunity_types = ['new_logo', 'expansion', 'cross_sell'] %}

-- Importing CTEs --
with active_org_date_spine as ( -- import date values (month only) for date spine
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id']) }} as unique_key,
        reporting_month,
        organization_id,
        account_id,
        account_owner_id,
        region,
        sub_region,
        segment
    from {{ ref('int_organization_spine_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
    group by all
),

organization_won_monthly as (
    select
        unique_key_w_org,
        sum(opportunities_decided) as opportunities_decided,
        sum(opportunities_won) as opportunities_won,
        {% for opportunity_type in opportunity_types %}  -- noqa
            sum(opportunities_{{ opportunity_type }}_decided) as opportunities_{{ opportunity_type }}_decided,  -- noqa
            sum(opportunities_{{ opportunity_type }}_won) as opportunities_{{ opportunity_type }}_won  -- noqa
        {% if not loop.last %} -- noqa
            , -- noqa
        {% endif %} -- noqa
        {% endfor %} -- noqa

    from {{ ref('int_opportunity_decided_region_organization_monthly') }}
    {% if is_incremental() %}
    where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
    group by 1
),

organization_revenue_generating_contracts_monthly as ( -- group by month and count distinct contracts contributing revenue
    select
        date_trunc(month, reporting_date) as reporting_month,
        organization_id,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id']) }} as unique_key,
        count(distinct contract_id) as contracts_generating_revenue
    from {{ ref('int_contract_revenue_daily') }}
    {% if is_incremental() %}
        where
        reporting_month >= '{{ max_date }}' -- noqa
            and revenue_usd > 0
    {% endif %}
    group by 1, 2
),

organization_golden_deel_monthly as (
    select *
    from {{ ref('int_organization_golden_deel_monthly') }}
    {% if is_incremental() %}
    where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_retention_monthly as (
    select *
    from {{ ref('int_retention_organization_monthly') }}
    {% if is_incremental() %}
    where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_revenue_monthly as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id']) }} as unique_key,
        reporting_month,
        organization_id,
        count(case
            when saas_revenue_usd > 0
                then nullif(primary_product_code, 'no_primary_product_attributed')
        end) as products_w_saas_revenue,
        count(case
            when saas_revenue_usd > 0 and primary_product_code in ('mob', 'it', 'gp', 'peo', 'eng', 'usp')
                then nullif(primary_product_code, 'no_primary_product_attributed')
        end) as non_core_products_w_saas_revenue,
        nullif(listagg(
            case
                when saas_revenue_usd > 0
                    then nullif(primary_product_code, 'no_primary_product_attributed')
            end, ' | '
        ) within group (order by primary_product_code),
        '') as primary_product_code_list,
        sum(recurring_revenue_usd) as recurring_revenue_usd,
        sum(unrealized_commitment_revenue_usd) as unrealized_commitment_revenue_usd
    from {{ ref('int_organization_revenue_monthly') }}
    {% if is_incremental() %}
    where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
    group by all
),

organization_won_order_forms_monthly as (
    select
        unique_key,
        new_commit_acv,
        renewal_acv
    from {{ ref('int_order_form_won_monthly') }}
    {% if is_incremental() %}
        where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

final as ( -- join all aggregations together and use date spine to represent all days for organization
    select
        acods.unique_key,
        acods.reporting_month,
        acods.organization_id,
        acods.account_id,
        acods.account_owner_id,
        acods.region,
        acods.sub_region,
        acods.segment,

        -- Closed Won, Expected MRR, and Line Item Quantity metrics
        ocwm.opportunities_won,
        ocwm.opportunities_decided,
        {% for opportunity_type in opportunity_types %}
            ocwm.opportunities_{{ opportunity_type }}_decided,
            ocwm.opportunities_{{ opportunity_type }}_won,
        {% endfor %}

        orm.is_churning_end_of_month,
        orm.is_churned_end_of_month,
        orm.is_active_start_of_month,
        orm.is_churned_end_of_month_after_active_12m,
        orm.was_active_12m,
        orm.is_churned_in_next_12m,
        orm.is_won_back_in_next_12m,

        orm.is_churning_end_of_month_org_above_500_usd,
        orm.is_active_start_of_month_org_above_500_usd,
        orm.is_churned_end_of_month_after_active_12m_org_above_500_usd,
        orm.was_active_12m_org_above_500_usd,
        orm.is_churned_in_next_12m_org_above_500_usd,
        orm.is_won_back_in_next_12m_org_above_500_usd,

        -- nrr and grr metrics
        orm.saas_revenue_usd_0m,
        orm.saas_revenue_usd_12m,
        orm.least_saas_revenue_usd_0m_12m,
        orm.revenue_usd_0m,
        orm.revenue_usd_12m,
        orm.least_revenue_usd_0m_12m,

        -- retention metrics based on saas revenue activity type
        orm.orgs_new_business_mom,
        orm.orgs_flat_mom,
        orm.orgs_price_up_mom,
        orm.orgs_price_down_mom,
        orm.orgs_at_risk_mom,
        orm.orgs_return_mom,
        orm.orgs_churn_mom,
        orm.orgs_win_back_mom,

        -- retention metrics for monthly and yearly MRR comparison based on saas revenue activity type
        orm.mrr_new_mom,
        orm.mrr_expanded_mom,
        orm.mrr_contracted_mom,
        orm.mrr_at_risk_mom,
        orm.mrr_returned_mom,
        orm.mrr_won_back_mom,
        orm.mrr_churned_mom,
        orm.mrr_expanded_yoy,
        orm.mrr_contracted_yoy,
        orm.mrr_churned_yoy,
        orm.mrr_cross_sell_yoy,

        -- retention metrics for calculating MoM, YoY and definitive churn + win-back rate
        orm.orgs_churning_end_of_month,
        orm.orgs_active_start_of_month,
        orm.orgs_churned_end_of_month_after_active_12m,
        orm.orgs_active_12m,
        orm.orgs_churned_in_next_12m,
        orm.orgs_won_back_in_next_12m,

        -- revenue generating contracts metric
        orgcm.contracts_generating_revenue,

        -- golden deel metrics
        ogdm.golden_deel_points,
        ogdm.is_organization_golden,

        -- products active
        orevm.products_w_saas_revenue,
        orevm.non_core_products_w_saas_revenue,
        coalesce(orevm.primary_product_code_list, 'no_primary_product_attributed') as primary_product_code_list,

        -- won order form ACV
        owofm.new_commit_acv,
        owofm.renewal_acv

    from active_org_date_spine as acods
        left join organization_won_monthly as ocwm
            on acods.unique_key = ocwm.unique_key_w_org
        left join organization_retention_monthly as orm
            on acods.unique_key = orm.unique_key
        left join organization_revenue_generating_contracts_monthly as orgcm
            on acods.unique_key = orgcm.unique_key
        left join organization_golden_deel_monthly as ogdm
            on acods.unique_key = ogdm.unique_key
        left join organization_revenue_monthly as orevm
            on acods.unique_key = orevm.unique_key
        left join organization_won_order_forms_monthly as owofm
            on acods.unique_key = owofm.unique_key
)

select *
from final
