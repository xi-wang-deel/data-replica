{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "global_payroll",
    tags = ["hourly", "transform"]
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

gb_contracts as (
    select
        *,
        case
            when status = 'completed'
                then false
            else true
        end as is_active_contract
    from fact_contracts
    where contract_type in ( 'global_payroll','gp_client_agreement')
),

final as (
    select
        date_til_today.date,
        date_til_today.is_month_last_day_or_now,
        gb_contracts.contract_id,
        gb_contracts.organization_id,
        gb_contracts.client_legal_entity_id as global_payroll_entity_id
    from date_til_today
    join gb_contracts
        on
            --created before the given day
            date_til_today.date >= gb_contracts.created_at
            and (
                    (--currently active
                        gb_contracts.is_active_contract = true
                        and gb_contracts.completed_at is null
                    )
                    or
                    (--currently inactive but deactivated before the given day
                        gb_contracts.is_active_contract = false
                        and gb_contracts.completed_at >= date_til_today.date
                    )
                )
)

select *
from final
