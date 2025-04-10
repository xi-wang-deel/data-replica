-- fact_entity_payroll_cycles_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_payroll',
    tags = ['ddd', 'ddd_source'],
    )
}}

with payroll_events as (
    select
        -- IDs
        events.payroll_event_id,
        settings.payroll_legal_entity_id,
        entities.organization_id,

        -- Strings
        events.payroll_payment_method,
        events.payroll_cycle_reference,
        events.state as cycle_state,
        events.action_state as cycle_action_state,
        settings.cycle_type,
        events.payroll_event_type,
        settings.experience_type,

        -- Dates
        events.cycle_start_date,
        events.cycle_end_date,

        -- Timestamps
        events.created_at as payroll_event_created_at

    from {{ ref('stg_deel_employment__payroll_events') }} as events
        inner join {{ ref('stg_deel_employment__payroll_settings') }} as settings
            on events.payroll_settings_id = settings.payroll_settings_id
        left join {{ ref('stg_deel_public__legal_entities') }} as entities
            on settings.payroll_legal_entity_id = entities.legal_entity_id
),

count_g2n_employees as (
    select
        g2n_report_id,
        count(distinct contract_oid) as total_employees_on_g2n
    from {{ ref('ddd_int_g2n_report_items_flattened') }}
    group by g2n_report_id
),

g2n_reports as (
    select
        -- IDs
        g2n.g2n_report_id,
        g2n.payroll_event_external_id,

        -- Strings

        -- Numerics
        g2n.employer_cost,
        g2n.net_salaries,
        g2n.liabilities,
        g2n_employee.total_employees_on_g2n,
        g2n.total_paid_through_deel,

        -- Dates
        g2n.pay_date

    from {{ ref('stg_deel_public__g2n_report') }} as g2n
        left join count_g2n_employees as g2n_employee
            on g2n.g2n_report_id = g2n_employee.g2n_report_id
    qualify row_number() over (partition by g2n.payroll_event_external_id order by g2n.g2n_created_at desc) = 1
),

organizations as (
    select
        organization_id,
        organization_uuid
    from {{ ref('stg_deel_public__organizations') }}
),

final as (
    select
        -- IDs
        events.payroll_event_id,
        events.payroll_legal_entity_id,
        orgs.organization_uuid as organization_id,
        g2n.g2n_report_id,

        -- Strings
        events.payroll_payment_method,
        events.payroll_cycle_reference,
        events.cycle_state,
        events.cycle_action_state,
        events.cycle_type,
        events.payroll_event_type,
        events.experience_type,

        -- Numerics
        g2n.employer_cost,
        g2n.net_salaries,
        g2n.liabilities,
        g2n.total_employees_on_g2n,
        g2n.total_paid_through_deel,

        -- Dates
        events.cycle_start_date,
        events.cycle_end_date,
        g2n.pay_date,

        -- Timestamps
        events.payroll_event_created_at

    from payroll_events as events
        left join g2n_reports as g2n
            on events.payroll_event_id = g2n.payroll_event_external_id
        left join organizations as orgs
            on events.organization_id = orgs.organization_id
    where not (events.experience_type = 'EOR' and orgs.organization_id != 3536) -- filtering out the EOR experience type for non-Deel, as Client's don't have access
)

select *
from final
