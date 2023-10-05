-- fact_gp_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'global_payroll',
    tags = ['hourly'],
    enabled = false
) }}

with dim_date as (
    select *
    from {{ ref('dim_date') }}
),

fact_contracts as (
    select *
    from {{ ref('fact_contracts') }}
),

date_til_today as (
    select
        date,
        case
            when date = last_day(date)
                then true
            when date = current_date()
                then true
            else false
        end as is_month_last_day_or_now
    from dim_date
    where date <= current_date()
),

gp_contracts as (
    select
        *,
        iff(status = 'completed', false, true) as is_active_contract
    from fact_contracts
    where contract_type in ('global_payroll', 'gp_client_agreement')
),

final as (
    select
        -- IDs
        gp_contracts.contract_id,
        gp_contracts.contract_oid,
        gp_contracts.organization_id,
        gp_contracts.client_legal_entity_id as global_payroll_entity_id,
        gp_contracts.contractor_profile_id,

        -- Strings
        gp_contracts.contract_type,
        gp_contracts.country,

        -- Numerics
        -- Booleans
        date_til_today.is_month_last_day_or_now,

        -- Dates
        date_til_today.date,

        -- Timestamps
        gp_contracts.effective_date as start_effective_date

    from date_til_today
    join gp_contracts
        on
            --created before the given day
            date_til_today.date >= gp_contracts.created_at
            and (
                    (--currently active
                        gp_contracts.is_active_contract = true
                        and gp_contracts.completed_at is null
                    )
                    or
                    (--currently inactive but deactivated before the given day
                        gp_contracts.is_active_contract = false
                        and gp_contracts.completed_at >= date_til_today.date
                    )
                )
)

select *
from final
