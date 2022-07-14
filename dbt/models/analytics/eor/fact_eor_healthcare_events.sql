{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

with new_health_enrolments as (
    select
        'first_enrolment' as event_type,
        eor_contract_id,
        dbt_valid_from as event_timestamp
    from
        {{ ref('eor_contract_snapshot') }}
    qualify
        ifnull(lag(health_insurance_plan_status) over (partition by eor_contract_id order by dbt_valid_from), 'x') != ifnull(health_insurance_plan_status, 'x')
        and health_insurance_plan_status = 'SIGNED_UP'
    ),


enrolment_plan_change as (
    select
        'enrolment_plan_change' as event_type,
        eor_contract_id,
        dbt_valid_from as event_timestamp
    from
        {{ ref('eor_contract_snapshot') }}
    qualify
        ifnull(lag(employee_selected_health_plan_id) over (partition by eor_contract_id order by dbt_valid_from), '0') != ifnull(employee_selected_health_plan_id, '0')
        and lag(employee_selected_health_plan_id) over (partition by eor_contract_id order by dbt_valid_from) is not null
        and employee_selected_health_plan_id is not null
        and health_insurance_plan_status = 'SIGNED_UP'
        and lag(health_insurance_plan_status) over (partition by eor_contract_id order by dbt_valid_from) = 'SIGNED_UP'
    ),

signed_up_during_a_month as (
    select
        eor_contract_id,
        date_trunc(month, dbt_valid_from) as date_month
    from
        {{ ref('eor_contract_snapshot') }}
    where health_insurance_plan_status = 'SIGNED_UP'
    group by 1,2
),

new_terminations as (
    select
        'final_termination' as event_type,
        eor_snap.eor_contract_id,
        eor.end_date as event_timestamp

    from
        {{ ref('eor_contract_snapshot') }} eor_snap
    left join {{ ref('fact_eor_contracts') }} eor on eor.eor_contract_id = eor_snap.eor_contract_id
    left join {{ ref('fact_contracts') }} fc on fc.contract_id = eor.contract_id
    join signed_up_during_a_month sudam on sudam.eor_contract_id = eor_snap.eor_contract_id and sudam.date_month = date_trunc(month, eor.end_date)
    where eor.end_date is not null
    and eor.end_date < current_date
    group by 1,2,3
),

termination_plan_change as (
    select
        'termination_plan_change' as event_type,
        eor_contract_id,
        dbt_valid_from as event_timestamp
    from
        {{ ref('eor_contract_snapshot') }}
    qualify
        ifnull(lag(employee_selected_health_plan_id) over (partition by eor_contract_id order by dbt_valid_from), '0') != ifnull(employee_selected_health_plan_id, '0')
        and lag(employee_selected_health_plan_id) over (partition by eor_contract_id order by dbt_valid_from) is not null
        and employee_selected_health_plan_id is not null
        and health_insurance_plan_status = 'SIGNED_UP'
        and lag(health_insurance_plan_status) over (partition by eor_contract_id order by dbt_valid_from) = 'SIGNED_UP'
    ),

new_offered as (
    select
        'first_offered' as event_type,
        eor_contract_id,
        date_trunc(day, dbt_valid_from) as event_timestamp
    from
        {{ ref('eor_contract_snapshot') }}
    qualify
        ifnull(lag(health_insurance_offer_status) over (partition by eor_contract_id order by dbt_valid_from), 'x') != ifnull(health_insurance_offer_status, 'x')
        and health_insurance_offer_status = 'OFFERED'
    ),

merged as (
    select * from new_health_enrolments
    union all
    select * from enrolment_plan_change
    union all
    select * from new_terminations
    union all
    select * from termination_plan_change
    union all
    select * from new_offered
    )

select
    {{ dbt_utils.surrogate_key(['event_type', 'eor_contract_id', 'event_timestamp']) }} as unique_key,
    event_type,
    eor_contract_id,
    event_timestamp
from merged
