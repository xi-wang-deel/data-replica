-- int_eor_expected_pay_dates.sql

{{ config(
    materialized = "view",
    schema = "deel_public",
    tags = ['hourly', 'eor']
) }}

with payroll_events as (
    select
        eve.payroll_settings_id,
        eve.cycle_end_date
    from {{ ref('stg_deel_employment__payroll_events') }} as eve
    where
        eve.state in ('OPEN', 'LOCKED')
        and eve.cycle_end_date > current_date()
        and eve.payroll_event_type = 'REGULAR'
),

final as (
    select
        e.eor_id,
        min(eve.cycle_end_date) as eor_expected_pay_date
    from {{ ref('stg_deel_public_eor__eors') }} as e
        left join {{ ref('stg_deel_employment__payroll_settings') }} as ps
            on
                e.legal_entity_id = ps.payroll_legal_entity_id
                and e.icp_id = ps.icp_id
                and ps.is_payroll_entity_setting_active
        left join payroll_events as eve
            on ps.payroll_settings_id = eve.payroll_settings_id

    group by 1
)

select *
from final
