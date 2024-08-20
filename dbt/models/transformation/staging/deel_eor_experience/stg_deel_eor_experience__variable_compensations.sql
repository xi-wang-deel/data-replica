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
        amount,

        --booleans
        has_incentive_plan,

        --dates
        effective_date,

        --timestamps
        created_at,
        incentive_plan_employee_signed_at,
        updated_at

    from {{ source('deel_eor_experience', 'variable_compensations') }}
    where _fivetran_deleted = false
)

select *
from final
