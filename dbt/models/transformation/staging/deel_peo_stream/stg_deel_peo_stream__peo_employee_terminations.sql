--stg_deel_peo_stream__peo_employee_terminations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo_stream',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_employee_termination_id,
        public_id,
        peo_contract_id,
        termination_impact_id,
        deel_termination_reason_id,
        custom_termination_reason_id,
        severance_document_id,

        -- Strings
        reason,
        termination_reason,
        type,
        status,
        eligible_for_rehire,
        eligible_for_rehire_reason,
        payment_method,
        employee_email,
        termination_impact,
        considerations,
        severance_type,

        -- Numerics
        severance_amount,
        time_off_unused_days,
        time_off_used_days,
        time_off_vacation_days_policy,
        missing_hours_from_cycle,

        -- Booleans
        has_informed_employee,
        is_sensitive,
        has_severance,

        -- Dates
        desired_contract_end_date,
        final_payment_date,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_peo_stream', 'peo_employee_terminations') }}
    where "_meta/op" != 'd'
    qualify row_number() over (partition by peo_contract_id order by updated_at desc) = 1
)

select *
from final
