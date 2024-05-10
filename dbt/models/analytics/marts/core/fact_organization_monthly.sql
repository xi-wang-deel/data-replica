-- fact_organization_monthly.sql

{{
  config(
    materialized = 'incremental',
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
    We execute two sets to establish variables:
        - current day of the week
        - lookback value of one rolling month from the max date in the existing table.

    We utilize the current day of the week to either build the model with or without a date filter.
    In the case that the current day of the week is Sunday/0 then we will not run the model with any incremental condition.
    This will mimic a full refresh of the data source.

    In the case that the day of the week is not Sunday, we execute an incremental build using the lookback date value on each importing CTE to reduce the volume of records for joins and transformations.
    During the execution of the model, we will log the date value for reference. */

{%- set date_query -%}
    select date_trunc(month, max(date))::date - interval '1 month' from {{ this }}
{% endset %}

{%- set current_day_of_week_query -%}
    select dayofweek(current_date)
{% endset %}

{%- if execute -%}
    {%- set date_result = run_query(date_query) -%}
    {%- set max_date = date_result.columns[0].values()[0] -%}

    {%- set current_day_of_week_results = run_query(current_day_of_week_query) -%}
    {%- set current_day_of_week = current_day_of_week_results.columns[0].values()[0] -%}
{% endif %}

{%- if current_day_of_week != 0 -%}
    {{ log("Utilizing incremental materialization with date filtering.", True) }}
    {{ log("Date Filter Value: " ~ max_date, True) }}
{% else %}
    {{ log("The current day of week is Sunday [" ~ current_day_of_week ~ "], materializing with NO date filtering (full refresh).", True) }}
{% endif %}


-- Importing CTEs --
with active_org_date_spine as ( -- import date values (month only) for date spine
    select *
    from {{ ref('int_organization_spine_monthly') }}
    {% if current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_daily_stats as ( -- import for data points on organization level
    select *
    from {{ ref('fact_organization_daily') }}
    {% if current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

org_rev_monthly as ( -- import organization revenue metrics on monthly granularity (nrr, churn, contract contributing revenue, etc)
    select *
    from {{ ref('int_organization_revenue_monthly') }}
    {% if current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

org_contracts_payable_monthly as ( -- import organization revenue metrics on monthly granularity (nrr, churn, contract contributing revenue, etc)
    select
        issued_month::date as date,
        organization_id::text as organization_id,
        business_unit::text as business_unit,
        count(distinct contract_id) as contracts_payable
    from {{ ref('int_contract_payable_monthly') }}
    {% if current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
    group by 1, 2, 3
),

organization_engage_monthly as (
    select *
    from {{ ref('int_organization_engage_monthly') }}
    {% if current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_payments_monthly as (
    select *
    from {{ ref('int_organization_payments_monthly') }}
    {% if current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_contracts_monthly as (
    select *
    from {{ ref('int_organization_contracts_monthly') }}
    {% if current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_monthly_agg as (
    select
        date_trunc(month, odc.date) as date,
        odc.organization_id,
        odc.business_unit,

        -- equity products created
        sum(odc.equities_created) as equities_created,

        -- payment product usage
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

        -- hr
        count(distinct case when odc.count_custom_data_reports > 0 then 'count_custom_data_reports' end) +
        count(distinct case when odc.count_custom_fields > 0 then 'count_custom_fields' end) +
        count(distinct case when odc.count_dashboards > 0 then 'count_dashboards' end) +
        count(distinct case when odc.count_direct_employees_logged_in > 0 then 'count_direct_employees_logged_in' end) +
        count(distinct case when odc.count_direct_employees_offboarded > 0 then 'count_direct_employees_offboarded' end) +
        count(distinct case when odc.count_direct_employees_onboarded > 0 then 'count_direct_employees_onboarded' end) +
        count(distinct case when odc.count_mass_edits > 0 then 'count_mass_edits' end) +
        count(distinct case when odc.count_number_of_workers_mass_edited > 0 then 'count_number_of_workers_mass_edited' end) +
        count(distinct case when odc.count_org_chart > 0 then 'count_org_chart' end) +
        count(distinct case when odc.count_time_offs > 0 then 'count_time_offs' end) +
        count(distinct case when odc.count_workflows_used > 0 then 'count_workflows_used' end) as sum_features_used,

        -- boolean check
        boolor_agg(odc.is_organization_active) as is_organization_active

    from organization_daily_stats as odc
    group by 1, 2, 3
),

final as ( -- join all aggregations together and use date spine to represent all days for organization
    select
        {{ dbt_utils.generate_surrogate_key(['acods.date', 'acods.organization_id', 'acods.business_unit']) }} as unique_key,
        {{ dbt_utils.generate_surrogate_key(['acods.date', 'acods.organization_id']) }} as organization_month_key,
        acods.date,
        acods.organization_id,
        acods.business_unit,
        acods.organization_custom_new_status,

        -- contracts
        ocm.contracts_active,

        -- terminations
        ocm.terminations_executed,
        ocm.terminations_addressable_executed,

        -- contract migrations
        ocm.eor_contracts_gp_migrated,

        -- contract addons
        ocm.addons_active,

        -- equity products created
        oacd.equities_created,

        -- engage plugins active
        oem.engage_plugins_active,

        -- payment product usage
        opm.deel_cards_active,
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

        -- contracts payable
        ocpm.contracts_payable,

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
        rc.contracts_revenue_contributing,

        -- revenues, MRR, & ARR
        rc.revenue_usd,
        rc.mrr_usd,
        rc.arr_usd,

        -- hr

        oacd.sum_features_used,

        -- CLV 12m
        round(rc.mrr_trailing_12m, 2) as mrr_trailing_12m,
        -- NRR 1m, 3m, 12m
        round(rc.mrr_prev_1m, 2) as mrr_prev_1m,
        round(rc.mrr_qual_1m, 2) as mrr_qual_1m,
        round(rc.mrr_prev_3m, 2) as mrr_prev_3m,
        round(rc.mrr_qual_3m, 2) as mrr_qual_3m,
        round(rc.mrr_prev_12m, 2) as mrr_prev_12m,
        round(rc.mrr_qual_12m, 2) as mrr_qual_12m,
        -- organization retention & churn
        rc.is_organization_qual_1m,
        rc.is_organization_retained_1m,
        rc.is_organization_churn_1m,
        rc.is_organization_new_1m,
        rc.is_organization_qual_3m,
        rc.is_organization_retained_3m,
        rc.is_organization_churn_3m,
        rc.is_organization_new_3m,
        rc.is_organization_qual_12m,
        rc.is_organization_retained_12m,
        rc.is_organization_churn_12m,
        rc.is_organization_new_12m,

        rc.is_organization_new_or_returning_1m,
        rc.is_organization_new_or_returning_3m,
        rc.is_organization_new_or_returning_12m,

        rc.contracts_revenue_contributing > 0 as is_organization_revenue_contributing,
        oacd.is_organization_active

    from
        active_org_date_spine as acods
        left join organization_monthly_agg as oacd
            on
                acods.date = oacd.date
                and acods.organization_id = oacd.organization_id
                and acods.business_unit = oacd.business_unit
        left join org_rev_monthly as rc
            on
                acods.date = rc.date
                and acods.organization_id = rc.organization_id
                and acods.business_unit = rc.business_unit
        left join org_contracts_payable_monthly as ocpm
            on
                acods.date = ocpm.date
                and acods.organization_id = ocpm.organization_id
                and acods.business_unit = ocpm.business_unit
        left join organization_engage_monthly as oem
            on
                acods.date = oem.date
                and acods.organization_id = oem.organization_id
                and acods.business_unit = oem.business_unit
        left join organization_payments_monthly as opm
            on
                acods.date = opm.date
                and acods.organization_id = opm.organization_id
                and acods.business_unit = opm.business_unit
        left join organization_contracts_monthly as ocm
            on
                acods.date = ocm.date
                and acods.organization_id = ocm.organization_id
                and acods.business_unit = ocm.business_unit
)

select *
from final
