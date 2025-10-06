-- looker_contract_usage.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with looker_billing_per_month as (
    select
        date_trunc('month', reference_date) as usage_month,
        reference_date,
        highest_value_role_billing_group,
        highest_value_role_price,
        total_users,
        total_price
    from {{ ref('looker_users_by_role_daily') }}
    qualify reference_date = max(reference_date) over (partition by highest_value_role_billing_group, usage_month)
),

current_looker_contract_monthly_usage as (
    select
        lc.looker_contract_id,
        lc.users_contract_commitment_usd,
        lbpm.usage_month as consumption_period,
        lc.is_currently_active as is_current_contract,
        sum(lbpm.total_price) as contract_period_usage_usd
    from looker_billing_per_month as lbpm
        inner join {{ ref('int_looker_contracts') }} as lc
            on lbpm.reference_date between lc.contract_start_date and lc.contract_end_date
    group by 1, 2, 3, 4
),

current_looker_contract_accumulated_usage as (
    select
        looker_contract_id,
        consumption_period,
        users_contract_commitment_usd,
        contract_period_usage_usd,
        is_current_contract,
        sum(contract_period_usage_usd) over (partition by looker_contract_id order by consumption_period) as contract_period_usage_accumulated_usd
    from current_looker_contract_monthly_usage
),

historical_consumption_data as (
    select distinct
        lc.looker_contract_id,
        lc.contract_start_date,
        lc.contract_end_date,
        lc.is_currently_active,
        lc.users_contract_commitment_usd,
        min(lbpm.usage_month) over (partition by lc.looker_contract_id) as first_daily_usage_record,
        datediff('months', lc.contract_start_date, first_daily_usage_record) as months_since_contract_start_to_first_daily_usage,
        lc.users_contract_commitment_usd / months_since_contract_start_to_first_daily_usage as monthly_expected_usage
    from {{ ref('int_looker_contracts') }} as lc
        full join looker_billing_per_month as lbpm
),

initial_looker_contract_state as (
    select
        looker_contract_id,
        contract_start_date,
        contract_end_date,
        date_trunc('month', contract_start_date) as consumption_period,
        monthly_expected_usage * months_since_contract_start_to_first_daily_usage as contract_period_usage_usd,
        monthly_expected_usage * months_since_contract_start_to_first_daily_usage as contract_period_usage_accumulated_usd,
        users_contract_commitment_usd - contract_period_usage_accumulated_usd as available_commitment_usd,
        is_currently_active as is_current_contract
    from historical_consumption_data
),

final as (
    select
        looker_contract_id,
        contract_start_date,
        contract_end_date,
        date_trunc('month', add_months(contract_start_date, -1)) as consumption_period,
        00.00 as contract_period_usage_usd,
        00.00 as contract_period_usage_accumulated_usd,
        users_contract_commitment_usd as available_commitment_usd,
        is_currently_active as is_current_contract
    from {{ ref('int_looker_contracts') }}
    union all
    select *
    from initial_looker_contract_state
    union all
    select
        clcau.looker_contract_id,
        ilcs.contract_start_date,
        ilcs.contract_end_date,
        clcau.consumption_period,
        clcau.contract_period_usage_usd,
        ilcs.contract_period_usage_accumulated_usd + clcau.contract_period_usage_accumulated_usd as contract_period_usage_accumulated_usd,
        ilcs.available_commitment_usd - clcau.contract_period_usage_accumulated_usd as available_commitment_usd,
        clcau.is_current_contract
    from current_looker_contract_accumulated_usage as clcau
        inner join initial_looker_contract_state as ilcs
            on clcau.looker_contract_id = ilcs.looker_contract_id

)

select
    {{ dbt_utils.generate_surrogate_key(['looker_contract_id', 'consumption_period']) }} as unique_key,
    *
from final
