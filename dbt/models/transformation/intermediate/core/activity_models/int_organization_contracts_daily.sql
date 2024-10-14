-- int_organization_contracts_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

-- Importing CTEs for different activity models
with active_contracts as (
    select
        * exclude organization_id,
        coalesce(organization_id::numeric::text, 'no_organization_attributed') as organization_id
    from {{ ref('int_contract_activity_daily') }}
),

final as ( -- aggregate and define KPIs for organization active contracts
    select
        {{ dbt_utils.generate_surrogate_key(['date', 'organization_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        date as reporting_date,
        organization_id,
        business_unit,
        primary_product_code,
        -- dont use count distinct - explodes run time
        count(iff(is_active_on_date = true, contract_id, null)) as contracts_active_daily,
        count(iff(is_new_on_date = true, contract_id, null)) as contracts_new,
        count(iff(is_contract_ended_on_date = true, contract_id, null)) as contracts_ended,
        count(iff(is_terminated = true, contract_id, null)) as terminations_executed,
        count(iff(is_termination_addressable = true, contract_id, null)) as terminations_addressable_executed,
        count(iff(is_active_on_date = true and payment_cycle_scale in ('daily', 'hourly'), contract_id, null)) as active_contracts_daily_frequency,
        count(iff(is_active_on_date = true and payment_cycle_scale in ('weekly', 'biweekly'), contract_id, null))
            as active_contracts_weekly_frequency,
        count(iff(is_active_on_date = true and payment_cycle_scale in ('semimonthly'), contract_id, null)) as active_contracts_semimonthly_frequency,
        count(iff(is_active_on_date = true and payment_cycle_scale in ('calendar-month', 'monthly'), contract_id, null))
            as active_contracts_monthly_frequency,
        count(iff(is_active_on_date = true and payment_cycle_scale is null, contract_id, null)) as active_contracts_other_frequency,

        min(iff(is_active_on_date = true, days_to_deactivation, null)) as min_days_to_deactivation,
        max(iff(is_active_on_date = true, days_to_deactivation, null)) as max_days_to_deactivation,
        avg(iff(is_active_on_date = true, days_to_deactivation, null)) as avg_days_to_deactivation

    from active_contracts
    group by 1, 2, 3, 4, 5
)

select *
from final
