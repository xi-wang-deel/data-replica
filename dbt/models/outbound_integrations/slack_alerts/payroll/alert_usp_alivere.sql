-- alert_usp_alivere

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

select
    le.legal_entity_id,
    le.legal_entity_name,
    gp.first_regular_payroll_cycle_completed_at,
    gp.has_embedded_payroll_enabled as is_usp,
    le.alviere_status
from
    {{ ref('dim_legal_entity') }} as le
    left join {{ ref('dim_gp_entities') }} as gp
        on le.legal_entity_id = gp.payroll_legal_entity_id
where
    (le.alviere_status <> 'ACTIVE' or le.alviere_status is null)
    and
    gp.has_embedded_payroll_enabled
    and
    gp.first_regular_payroll_cycle_completed_at < current_date + 10
    and
    gp.first_regular_payroll_cycle_completed_at > current_date
    and
    gp.first_regular_payroll_approved_at is not null
order by 1
