-- fact_organization_daily.sql

{{
  config(
    materialized = 'incremental',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'core',
    unique_key = 'unique_key',
    incremental_strategy = 'delete+insert',
    on_schema_change = 'sync_all_columns',
    tags = ['daily', 'core']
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

{%- if execute and current_day_of_week != 0 -%}
    {{ log("Utilizing incremental materialization with date filtering.", True) }}
    {{ log("Date Filter Value: " ~ max_date, True) }}
{% else %}
    {{ log("The current day of week is Sunday [" ~ current_day_of_week ~ "], materializing with NO date filtering (full refresh).", True) }}
{% endif %}


-- import and transform custom Account owner information --
with account_owner_by_org_by_day as (
    select
        partition_date,
        account_id,
        account_owner_id as owner_id,
        organization_id::text as organization_id,
        first_account_owner_id,
        {{ dbt_utils.generate_surrogate_key(['partition_date', 'organization_id']) }} as unique_key
    from {{ ref('int_salesforce_accounts_daily') }}
    {% if is_incremental() and current_day_of_week != 0 %}
      where partition_date >= '{{ max_date }}' -- noqa
    {% endif %}
),

first_account_owners as (
    -- We need a separate CTE that can be joined on organization_id only, for when revenue date comes before the org's
    -- first partition_date
    select
        organization_id::text as organization_id,
        max(first_account_owner_id) as owner_id,
        max(account_id) as account_id
    from account_owner_by_org_by_day
    group by 1
),

-- Importing CTEs --
organization_spine_daily as ( -- bring in organization daily spine
    select *
    from {{ ref('int_organization_spine_daily') }}
    {% if is_incremental() and current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

contracts_active_by_org_by_day as (
    select *
    from {{ ref('int_organization_contracts_daily') }}
    {% if is_incremental() and current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

revenue_by_org_by_day as (
    select *
    from {{ ref('int_organization_revenue_daily') }}
    {% if is_incremental() and current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

invoices_paid_by_org_by_day as (
    select *
    from {{ ref('int_organization_invoices_paid_daily') }}
    {% if is_incremental() and current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

csat_ratings_by_org_by_day as (
    select *
    from {{ ref('int_organization_csat_daily') }}
    {% if is_incremental() and current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

payments_by_org_by_day as (
    select *
    from {{ ref('int_organization_payments_daily') }}
    {% if is_incremental() and current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

zd_tickets_by_org_by_day as (
    select *
    from {{ ref('int_organization_zd_tickets_daily') }}
    {% if is_incremental() and current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

gmv_by_org_by_day as (
    select *
    from {{ ref('int_organization_gmv_daily') }}
    {% if is_incremental() and current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

engage_plugins_by_org_by_day as (
    select *
    from {{ ref('int_organization_engage_daily') }}
    {% if is_incremental() and current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

equities_by_org_by_day as (
    select *
    from {{ ref('int_organization_equities_daily') }}
    {% if is_incremental() and current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

api_usage_by_org_by_day as (
    select *
    from {{ ref('int_organization_api_daily') }}
    {% if is_incremental() and current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

deel_hr_by_org_by_day as (
    select *
    from {{ ref('int_organization_deelhr_daily') }}
    {% if is_incremental() and current_day_of_week != 0 %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),


final as ( -- join all activity tables to the data spine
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

        -- contracts
        caod.contracts_active,

        -- terminations
        caod.terminations_executed,
        caod.terminations_addressable_executed,

        -- contract migrations
        caod.eor_contracts_gp_migrated,

        -- contract addons
        caod.addons_active,

        -- equity products created
        equ.equities_created,

        -- engage plugins active
        ep.engage_plugins_active,

        -- payment product usage
        payments.deel_cards_active,
        payments.deel_advances_used,

        -- api usage
        api.api_calls_requested,

        -- zd tickets
        zd_tickets.zd_tickets_created,

        -- csat ratings
        csat.reviews_submitted,
        csat.good_reviews_submitted,
        csat.bad_reviews_submitted,
        csat.neutral_reviews_submitted,

        -- invoices
        ipod.invoices_paid,
        round(ipod.amount_usd_paid, 2) as amount_usd_paid,

        -- gmv
        round(gmv.gmv_amount_usd, 2) as gmv_amount_usd,
        round(gmv.gmv_paid_amount_usd, 2) as gmv_paid_amount_usd,
        round(gmv.gmv_processing_amount_usd, 2) as gmv_processing_amount_usd,
        round(gmv.gmv_pending_amount_usd, 2) as gmv_pending_amount_usd,
        round(gmv.gmv_open_amount_usd, 2) as gmv_open_amount_usd,

        -- revenues, MRR, & ARR
        rod.revenue_usd,
        rod.mrr_usd,
        rod.arr_usd,

        -- boolean check
        rod.revenue_usd > 0 or caod.contracts_active > 0 as is_organization_active,


        -- deel hr
        deel_hr.count_custom_data_reports,
        deel_hr.count_custom_fields,
        deel_hr.count_dashboards,
        deel_hr.count_direct_employees,
        deel_hr.count_direct_employees_logged_in,
        deel_hr.count_direct_employees_offboarded,
        deel_hr.count_direct_employees_onboarded,
        deel_hr.count_mass_edits,
        deel_hr.count_number_of_workers_mass_edited,
        deel_hr.count_org_chart,
        deel_hr.count_time_offs,
        deel_hr.count_workflows_used,

        deel_hr.is_custom_data_reports_used_on_date,
        deel_hr.is_custom_fields_used_on_date,
        deel_hr.is_dashboards_used_on_date,
        deel_hr.is_deel_hr_auto_enabled,
        deel_hr.is_deel_hr_enabled,
        deel_hr.is_deel_hr_feature_active_on_date,
        deel_hr.is_mass_edits_used_on_date,
        deel_hr.is_org_chart_used_on_date,
        deel_hr.is_time_offs_used_on_date,
        deel_hr.is_workflow_used_on_date,
        deel_hr.is_deel_hr_active_on_date,
        deel_hr.are_direct_employees_logged_in_on_date,
        deel_hr.are_direct_employees_offboarded_on_date,
        deel_hr.are_direct_employees_onboarded_on_date

    from organization_spine_daily as dos
        left join account_owner_by_org_by_day as aood
            on
                dos.date::date = aood.partition_date::date
                and dos.organization_id = aood.organization_id
        left join first_account_owners as fao
            on dos.organization_id = fao.organization_id
        left join contracts_active_by_org_by_day as caod
            on
                dos.date::date = caod.date::date
                and dos.organization_id = caod.organization_id
                and dos.business_unit = caod.business_unit
        left join revenue_by_org_by_day as rod
            on
                dos.date::date = rod.date::date
                and dos.organization_id = rod.organization_id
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
                dos.date::date = equ.date::date
                and dos.organization_id = equ.organization_id
                and dos.business_unit = equ.business_unit
        left join api_usage_by_org_by_day as api
            on
                dos.date::date = api.date::date
                and dos.organization_id = api.organization_id
                and dos.business_unit = api.business_unit
        left join deel_hr_by_org_by_day as deel_hr
            on
                dos.date = deel_hr.date
                and dos.organization_id = deel_hr.organization_id
                and dos.business_unit = deel_hr.business_unit
)

select *
from final
