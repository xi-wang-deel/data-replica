-- stg_deel_eor_experience__variable_compensations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (
    select

        --primary key
        id as variable_compensation_id,

        --ids
        eor_sow_id,
        parent_id,
        amendment_flow_id,

        --strings
        title,
        type,
        timeline,
        incentive_plan_employee_signature,
        incentive_plan_details,

        --numerics
        try_to_number(amount::varchar) as amount,

        --booleans
        has_incentive_plan,

        --dates
        effective_date::timestamp_ntz as effective_date,

        --timestamps
        created_at::timestamp_ntz as created_at,
        incentive_plan_employee_signed_at::timestamp_ntz as incentive_plan_employee_signed_at,
        updated_at::timestamp_ntz as updated_at

    from {{ source('deel_eor_experience_stream', 'variable_compensations') }}
    where "_meta/op" != 'd'
)

select *
from final
