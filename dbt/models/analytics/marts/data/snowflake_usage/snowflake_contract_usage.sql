-- snowflake_contract_usage.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with current_snowflake_contract_monthly_usage as (
    select
        sc.contract_number,
        sc.contract_start_date,
        sc.contract_end_date,
        saud.date as consumption_period,
        sc.contract_commitment,
        sc.is_currently_active as is_current_contract,
        sum(saud.total_spend_usd) as contract_period_usage_usd
    from {{ ref('snowflake_account_usage_daily') }} as saud
        inner join {{ ref('int_snowflake_contracts') }} as sc on saud.date between sc.contract_start_date and sc.contract_end_date
    group by 1, 2, 3, 4, 5, 6
),

current_snowflake_contract_accumulated_usage as (
    select
        contract_number,
        contract_start_date,
        contract_end_date,
        consumption_period,
        contract_commitment,
        contract_period_usage_usd,
        is_current_contract,
        sum(contract_period_usage_usd) over (partition by contract_number order by consumption_period) as contract_period_usage_accumulated_usd
    from current_snowflake_contract_monthly_usage
),

final as (
    select
        contract_number,
        contract_start_date,
        contract_end_date,
        add_months(contract_start_date, -1) as consumption_period,
        00.00 as contract_period_usage_usd,
        00.00 as contract_period_usage_accumulated_usd,
        contract_commitment as available_commitment_usd,
        is_currently_active as is_current_contract
    from {{ ref('int_snowflake_contracts') }}
    union all
    select
        contract_number,
        contract_start_date,
        contract_end_date,
        consumption_period,
        contract_period_usage_usd,
        contract_period_usage_accumulated_usd,
        contract_commitment - contract_period_usage_accumulated_usd as available_commitment_usd,
        is_current_contract
    from current_snowflake_contract_accumulated_usage
)

select
    {{ dbt_utils.generate_surrogate_key(['contract_number', 'consumption_period']) }} as unique_key,
    *
from final
