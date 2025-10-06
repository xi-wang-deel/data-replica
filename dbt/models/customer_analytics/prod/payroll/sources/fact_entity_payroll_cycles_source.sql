-- fact_entity_payroll_cycles_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_payroll',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with payroll_events as (
    select
        -- IDs
        events.payroll_event_id,
        entities.public_id as legal_entity_id,
        entities.organization_id,

        -- Strings
        events.payroll_payment_method,
        events.payroll_cycle_reference,
        events.state as cycle_state,
        events.action_state as cycle_action_state,
        settings.cycle_type,
        events.payroll_event_type,
        settings.experience_type,
        country.currency_code as g2n_currency_code,
        coalesce(
            events.metadata['centralBankFxRate']['destinationCurrency']::string,
            events.metadata['customFxRates'][0]['destinationCurrency']::string
        ) as fx_destination_currency,
        coalesce(
            events.metadata['centralBankFxRate']['sourceCurrency']::string,
            events.metadata['customFxRates'][0]['sourceCurrency']::string
        ) as fx_source_currency,

        -- Numerics
        coalesce(
            to_number(events.metadata['centralBankFxRate']['rate']::string, 12, 4),
            to_number(events.metadata['customFxRates'][0]['rate']::string, 12, 4)
        ) as fx_rate,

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
        left join {{ ref('stg_seeds_countries') }} as country
            on entities.country_code = country.alpha_2
    where events.action_state in ('PENDING_PACKAGE_APPROVAL', 'AWAITING_SELF_PAYMENT', 'AWAITING_GP_PAYMENT', 'COMPLETE')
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
        g2n.total_paid_through_deel,

        -- Dates
        g2n.pay_date

    from {{ ref('stg_deel_public__g2n_report') }} as g2n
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
        events.legal_entity_id,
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
        events.g2n_currency_code,
        events.fx_destination_currency,
        events.fx_source_currency,

        -- Numerics
        coalesce(events.fx_rate, fx.fx_rate)::number(38, 8) as conversion_rate,
        g2n.employer_cost,
        g2n.net_salaries,
        g2n.liabilities,
        g2n.total_paid_through_deel,

        -- Dates
        events.cycle_start_date,
        events.cycle_end_date,
        g2n.pay_date,

        -- Timestamps
        events.payroll_event_created_at

    from payroll_events as events
        inner join g2n_reports as g2n
            on events.payroll_event_id = g2n.payroll_event_external_id
        left join organizations as orgs
            on events.organization_id = orgs.organization_id
        left join {{ ref('ddd_daily_forex_rates') }} as fx
            on
                events.g2n_currency_code = fx.to_currency
                and coalesce(events.cycle_end_date, current_date())::date = fx.conversion_date::date
)

select *
from final
