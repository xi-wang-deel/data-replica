-- fivetran_contract_usage.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with current_fivetran_contact_monthly_usage as (
    select
        fc.contract_id,
        fc.contract_commitment as contract_commitment,
        date(fdum.date_month) as consumption_period,
        fc.is_currently_active,
        fc.previous_contract_balance,
        fc.contract_start_date,
        fc.contract_end_date,
        fdum.destination_name,
        sum(fdum.dollars_spent) as contract_period_usage_usd
    from {{ ref('fivetran_destination_usage_monthly') }} as fdum
        inner join {{ ref('int_fivetran_contracts') }} as fc
            on date(fdum.date_month) between fc.contract_start_date and fc.contract_end_date
    group by 1, 2, 3, 4, 5, 6, 7, 8
),

current_fivetran_contract_accumulated_usage as (
    select
        contract_id,
        contract_start_date,
        contract_end_date,
        consumption_period,
        contract_commitment,
        coalesce(contract_period_usage_usd, 00.00) as contract_period_usage_usd,
        is_currently_active,
        destination_name,
        sum(coalesce(contract_period_usage_usd, 0.00)) over (partition by contract_id order by consumption_period)
        + (coalesce(previous_contract_balance, 00.00) * -1) as contract_period_usage_accumulated_usd
    from current_fivetran_contact_monthly_usage
),

final as (
    select
        contract_id,
        contract_start_date,
        contract_end_date,
        'All Destinations' as destination_name,
        date_trunc('month', contract_start_date) as consumption_period,
        00.00 as contract_period_usage_usd,
        00.00 as contract_period_usage_accumulated_usd,
        contract_commitment as available_commitment_usd,
        is_currently_active
    from {{ ref('int_fivetran_contracts') }}
    union all
    select
        contract_id,
        contract_start_date,
        contract_end_date,
        destination_name,
        consumption_period,
        contract_period_usage_usd,
        contract_period_usage_accumulated_usd,
        contract_commitment - contract_period_usage_accumulated_usd as available_commitment_usd,
        is_currently_active
    from current_fivetran_contract_accumulated_usage
)

select
    {{ dbt_utils.generate_surrogate_key(['contract_id', 'consumption_period', 'contract_period_usage_usd', 'destination_name']) }} as unique_key,
    *
from final
