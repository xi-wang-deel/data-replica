-- fact_payroll_processing.sql

{{ config(
    materialized = 'table',
    unique_key = 'employment_payroll_event_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with payslips as (
    select
        payslip_id,
        payroll_package_id,
        payroll_event_external_id,
        contract_oid,
        expected_payslips_published_date,
        status as last_payslip_status,
        created_at as last_payslip_created_at,
        published_at as last_payslip_published_at,
        payslip_publishing_status = 'on_time' or payslip_publishing_status = 'early' as is_payslip_published_on_time
    from {{ ref('fact_payslips') }}
    qualify row_number() over (partition by payroll_event_external_id, contract_oid order by created_at desc) = 1
),

payout_requests as (
    select
        payroll_event_id,
        contract_oid,
        payout_request_id,
        payout_package_id,
        third_party_id,
        status as payout_request_status,
        payout_request_payment_timeliness,
        amount as payout_request_amount,
        last_request_created_at,
        last_request_approved_at,
        last_request_payment_done_at,
        payout_request_due_date,
        payout_request_deleted_at
    from {{ ref('int_payout_requests_enriched') }}
    qualify row_number() over (partition by payroll_event_id, contract_oid order by first_request_created_at desc) = 1
),

g2n_items as (
    select
        contract_oid,
        g2n_report_id,
        sum(base_salary) as base_salary,
        sum(gross_pay) as gross_pay,
        sum(net_pay) as net_pay,
        sum(eor_ops_net_salary) as eor_ops_net_salary,
        sum(paid_through_deel) as paid_through_deel,
        sum(not_paid_through_deel) as not_paid_through_deel,
        sum(employer_cost) as employer_cost,
        sum(funding_amount) as funding_amount
    from {{ ref('int_g2n_report_items_flattened') }}
    where deleted_at is null
    group by contract_oid, g2n_report_id
),

final as (
    select
        -- IDs
        /* employee / employment fields */
        epe.employment_payroll_event_id,
        epe.employment_id,
        epe.contract_oid,
        contracts.contract_id,
        contracts.worker_profile_id,
        contracts.worker_user_id,
        /* payroll cycle fields */
        epe.payroll_event_id,
        /* client fields */
        epe.payroll_legal_entity_id,
        payrolls.organization_id,
        /* G2N fields */
        g2n.g2n_report_id,
        /* payout request fields */
        pr.payout_request_id,
        pr.payout_package_id,
        pr.third_party_id,
        /* payslips fields */
        payslips.payslip_id,
        payslips.payroll_package_id,

        -- STRINGS
        /* employee / employment fields */
        contracts.contract_type_main,
        epe.employee_status,
        /* payroll cycle fields */
        epe.payroll_cycle_reference,
        epe.cycle_state,
        epe.payroll_event_type,
        epe.experience_type,
        epe.cycle_action_state,
        payrolls.payroll_payment_method,
        /* client fields */
        org.name as organization_name,
        payrolls.payroll_legal_entity_name,
        payrolls.payroll_legal_entity_country_code,
        /* G2N fields */
        /* payout request fields */
        pr.payout_request_status,
        pr.payout_request_payment_timeliness,
        /* payslips fields */
        payslips.last_payslip_status,

        -- NUMERICS
        /* employee / employment fields */
        /* payroll cycle fields */
        payrolls.payroll_current_version,
        /* client fields */
        /* G2N fields */
        g2n_items.base_salary,
        g2n_items.gross_pay,
        coalesce(g2n_items.net_pay, g2n_items.eor_ops_net_salary) as net_pay,
        g2n_items.paid_through_deel,
        g2n_items.not_paid_through_deel,
        g2n_items.employer_cost,
        g2n_items.funding_amount,
        /* payout request fields */
        pr.payout_request_amount,
        /* payslips fields */

        -- BOOLEANS
        /* employee / employment fields */
        /* payroll cycle fields */
        payrolls.is_soft_gp_enabled,
        payrolls.has_embedded_payroll_enabled,
        g2n.has_blocking_errors as has_g2n_blocking_errors,
        /* client fields */
        /* G2N fields */
        /* payout request fields */
        pr.last_request_created_at,
        pr.last_request_approved_at,
        pr.last_request_payment_done_at,
        /* payslips fields */
        payslips.is_payslip_published_on_time,

        -- DATES
        /* employee / employment fields */
        /* payroll cycle fields */
        epe.cycle_start_date,
        epe.cycle_lock_at,
        epe.cycle_end_date,
        /* client fields */
        /* G2N fields */
        /* payout request fields */
        pr.payout_request_due_date,
        /* payslips fields */
        payslips.expected_payslips_published_date,

        -- TIMESTAMPS
        /* employee / employment fields */
        /* payroll cycle fields */
        payrolls.payroll_event_created_at,
        /* client fields */
        /* G2N fields */
        /* payout request fields */
        /* payslips fields */
        payslips.last_payslip_created_at,
        payslips.last_payslip_published_at

    from {{ ref('int_deel_employment_payroll_events_joined') }} as epe
        inner join {{ ref('int_payroll_events') }} as payrolls
            on epe.payroll_event_id = payrolls.payroll_event_id
        inner join {{ ref('int_contracts') }} as contracts
            on epe.contract_oid = contracts.contract_oid
        left join {{ ref('base_organization') }} as org
            on payrolls.organization_id = org.organization_id
        left join {{ ref('int_g2n_reports') }} as g2n
            on
                epe.payroll_event_id = g2n.payroll_event_external_id
                and g2n.order_g2n_per_payroll_cycle = 1
        left join g2n_items
            on
                g2n.g2n_report_id = g2n_items.g2n_report_id
                and epe.contract_oid = g2n_items.contract_oid
        left join {{ ref('int_deel_employees') }} as deel_contracts
            on contracts.worker_profile_id = deel_contracts.hris_profile_id
        left join payout_requests as pr
            on
                epe.payroll_event_id = pr.payroll_event_id
                and epe.contract_oid = pr.contract_oid
        left join payslips
            on
                epe.payroll_event_id = payslips.payroll_event_external_id
                and epe.contract_oid = payslips.contract_oid
    where
        g2n.g2n_deleted_at is null
        and pr.payout_request_deleted_at is null
        and deel_contracts.engage_org_profile_id is null --PK is null to remove deel employees
)

select *
from final
