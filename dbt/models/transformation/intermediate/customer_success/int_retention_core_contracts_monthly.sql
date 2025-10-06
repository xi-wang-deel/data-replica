-- int_retention_core_contracts_monthly

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with contracts_daily as (
    select
        reporting_date,
        contract_id,
        primary_product_code,
        organization_id,
        is_retained_on_date
    from {{ ref('int_retention_core_contracts_daily') }}
),

contracts_monthly as (
    select
        date_trunc('month', reporting_date) as reporting_month,
        contract_id,
        primary_product_code,
        any_value(organization_id) as organization_id,
        min(iff(is_retained_on_date, reporting_date, null)) as first_retained_date_in_month,
        max(iff(is_retained_on_date, reporting_date, null)) as last_retained_date_in_month
    from contracts_daily
    group by 1, 2, 3
),

contracts_monthly_with_lags as (
    select
        *,
        lag(first_retained_date_in_month, -1) over (partition by contract_id order by reporting_month) as first_retained_date_next_month,
        lag(last_retained_date_in_month, 1) over (partition by contract_id order by reporting_month) as last_retained_date_past_month
    from contracts_monthly
),

-- Add monthly retention flags
contracts_monthly_status_flags as (
    select
        *,
        case
            when last_retained_date_past_month is null then false
            when first_retained_date_in_month is null then false
            when first_retained_date_in_month - interval '1 day' = last_retained_date_past_month then true
            else false
        end as is_retained_start_of_month,
        case
            when last_retained_date_in_month >= current_date - interval '1 day' then true
            when first_retained_date_next_month is null then false
            when last_retained_date_in_month + interval '1 day' = first_retained_date_next_month then true
            else false
        end as is_retained_end_of_month
    from contracts_monthly_with_lags
),

-- Calculate first retained month indicator
contracts_first_retained_month as (
    select
        *,
        min(iff(is_retained_end_of_month, reporting_month, null))
            over (partition by contract_id order by reporting_month) as first_retained_month,
        reporting_month < first_retained_month as is_before_first_retained_month,
        first_retained_month = reporting_month as is_first_retained_month
    from contracts_monthly_status_flags
),

contracts_status_classified as (
    select
        *,
        case
            when is_first_retained_month then 'new'
            when is_retained_start_of_month and is_retained_end_of_month then 'retained'
            when is_retained_start_of_month and not is_retained_end_of_month then 'churn'
            when not is_retained_start_of_month and not is_retained_end_of_month and first_retained_date_in_month is null then 'churned'
            when not is_retained_start_of_month and not is_retained_end_of_month then 'return_and_churn'
            when not is_retained_start_of_month and is_retained_end_of_month then 'return'
        end as contract_retention_status
    from contracts_first_retained_month
    where not is_before_first_retained_month
),

contracts_status_business_unit_enriched as (
    select
        csc.*,
        ssbu.business_unit
    from contracts_status_classified as csc
        left join {{ ref('stg_seeds_business_units') }} as ssbu
            on csc.primary_product_code = ssbu.primary_product_code
),

final as (
    select
        -- pk
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'contract_id', 'primary_product_code']) }} as unique_key,
        -- date
        reporting_month,
        first_retained_date_in_month,
        last_retained_date_in_month,
        iff(contract_retention_status = 'new', first_retained_date_in_month, null) as new_date,
        iff(contract_retention_status in ('churn', 'return_and_churn'), last_retained_date_in_month, null) as churn_date,
        iff(contract_retention_status in ('return', 'return_and_churn'), first_retained_date_in_month, null) as return_date,
        -- ids
        contract_id,
        organization_id,
        -- string
        primary_product_code,
        business_unit,
        contract_retention_status,
        -- booleans
        is_retained_start_of_month,
        is_retained_end_of_month
    from contracts_status_business_unit_enriched
)

select *
from final
