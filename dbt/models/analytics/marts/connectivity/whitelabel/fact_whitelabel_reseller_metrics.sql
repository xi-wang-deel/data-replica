-- fact_whitelabel_reseller_metrics.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

{% set cutoff_date = '2024-01-01' %}

with resellers as (

    select
        organization_id,
        client_category,
        is_whitelabel_enabled,
        whitelabel_enabled_at,
        reseller_tagged_at,
        case
            when client_category in ('white-label reseller', 'white-label only') then whitelabel_enabled_at
            when client_category = 'reseller only' then reseller_tagged_at
        end as reporting_start_at
    from {{ ref('dim_whitelabel_resellers') }}

),

-- # of active contracts by org, month and type
contracts_monthly as (

    select
        organization_id::string as organization_id,
        date_trunc('month', date) as reporting_month,
        contract_type_main,
        count(distinct contract_id) as n_active_contracts
    from {{ ref('int_contract_activity_daily') }}
    where
        organization_id is not null
        and is_active_on_date = true
        and date >= '{{ cutoff_date }}'
    group by 1, 2, 3

),

contract_count_aggregated as (

    select
        organization_id,
        reporting_month,
        object_agg(contract_type_main, n_active_contracts) as contract_count_object,
        sum(n_active_contracts) as total_n_active_contracts
    from contracts_monthly
    group by 1, 2

),

revenue_monthly as (

    select
        organization_id,
        reporting_month,
        sum(revenue_usd) as revenue_usd,
        sum(arr_usd) as arr_usd
    from {{ ref('int_organization_revenue_monthly') }}
    where
        revenue_usd is not null
        and organization_id != 'no_organization_attributed'
        and reporting_month >= '{{ cutoff_date }}'
    group by 1, 2

),

calendar as (

    select distinct first_day_of_month as reporting_month
    from {{ ref('dim_date') }}
    where date between '{{ cutoff_date }}' and current_date

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['resellers.organization_id', 'calendar.reporting_month']) }} as pk,
        resellers.organization_id,
        calendar.reporting_month,
        resellers.client_category,

        coalesce(contract_count_aggregated.total_n_active_contracts, 0) as count_active_contracts,
        coalesce(contract_count_aggregated.contract_count_object, object_construct()) as contract_count_details,
        -- revenue and ARR only if active contract
        iff(count_active_contracts > 0, coalesce(revenue_monthly.revenue_usd, 0), 0) as revenue_usd,
        iff(count_active_contracts > 0, coalesce(revenue_monthly.arr_usd, 0), 0) as arr_usd,

        resellers.is_whitelabel_enabled,
        resellers.whitelabel_enabled_at,
        resellers.reseller_tagged_at

    from calendar
        cross join resellers
        left join contract_count_aggregated
            on
                resellers.organization_id = contract_count_aggregated.organization_id
                and calendar.reporting_month = contract_count_aggregated.reporting_month
        left join revenue_monthly
            on
                resellers.organization_id = revenue_monthly.organization_id
                and calendar.reporting_month = revenue_monthly.reporting_month

    where calendar.reporting_month >= date_trunc('month', resellers.reporting_start_at) -- include data starting from reporting start month

)

select *
from final
