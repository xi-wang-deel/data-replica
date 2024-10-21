-- ic_forecast_model_input_payment_cycle_enriched

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'payment_cycle_id',
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with unique_work_statements as (
    select
        contract_id,
        cycle_scale,
        cycle_end_type,
        is_pay_before_weekends,
        first_cycle_day,
        second_cycle_day,
        payment_due_days,
        row_number() over (partition by contract_id order by to_be_applied_at desc) as last_work_statements_contract

    from {{ ref('stg_deel_public__work_statements') }}
    -- Pick the most recent work statement by selection the last to_be_applied_at
    qualify last_work_statements_contract = 1
),

ic_contracts as (
    select contract_id
    from {{ ref('int_contracts') }}
    where
        contract_type_main = 'ic'
        and status not in ('user_cancelled', 'cancelled')
),

payment_cycle_enriched as (
    select
        pc.payment_cycle_id,
        pc.contract_id,
        pc.start_at,
        pc.end_at,
        pc.due_at,
        pc.status,
        ws.cycle_scale as payment_cycle_scale,
        ws.cycle_end_type,
        ws.is_pay_before_weekends,
        ws.first_cycle_day,
        ws.second_cycle_day,
        ws.payment_due_days

    from {{ ref('stg_deel_public__payment_cycle') }} as pc
        inner join ic_contracts as c on pc.contract_id = c.contract_id
        left join unique_work_statements as ws on pc.contract_id = ws.contract_id
    where
        pc.status = 'active'
        and pc.end_at >= current_date
),

final as (
    select
        -- IDs
        payment_cycle_id,
        contract_id,

        -- Strings
        payment_cycle_scale,
        cycle_end_type,

        -- Numerics
        first_cycle_day,
        second_cycle_day,
        payment_due_days,

        -- Booleans
        status,
        is_pay_before_weekends,

        -- Dates

        -- Timestamps
        start_at,
        end_at,
        due_at

        -- Semi-structured data


    from payment_cycle_enriched
)

select *
from final
