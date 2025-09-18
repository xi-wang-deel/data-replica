-- int_payroll_processing.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with employment_payroll_events as (
    select * from {{ ref('int_deel_employment_payroll_events_joined') }}
),

g2n_items as (
    select * from {{ ref('int_g2n_items_grouped_by_contracts') }}
),

g2n_reports as (
    select * from {{ ref('int_g2n_reports') }} where g2n_deleted_at is null
),

/* Need to join g2n report to get payroll_cycle_id that to use in downstream join.
    The join should use payroll event ID instead of G2N report ID because
     some contracts in a cycle don't have a G2N report ID
*/
g2n_validations as (
    select
        g2nv.g2n_report_id,
        g2nv.contract_oid,
        g2nv.category as g2n_validation_category,
        g2nv.is_contract_in_client_payroll_report,
        g2n.payroll_event_external_id
    from {{ ref('stg_deel_public__g2n_report_validations') }} as g2nv
        inner join g2n_reports as g2n
            on g2nv.g2n_report_id = g2n.g2n_report_id
    where
        g2n.order_g2n_per_payroll_cycle = 1 --remove g2n reports with same payroll event id
        and g2n.has_blocking_errors = false
),

/* to check downstream if the cycle has at least one payroll_package created */
payroll_packages as (
    select distinct payroll_event_external_id
    from {{ ref('int_payroll_package_enriched') }}
),

/* get distinct cycle and contracts to identify cases in G2N report but missing
    in employment.employment_payroll_events source  */
cycle_contracts_employment_payroll_events as (
    select distinct
        contract_oid,
        payroll_event_id
    from employment_payroll_events
),

/* contract and cycle in G2N report but missing in employment.employment_payroll_events source */
g2n_minus_employment_payroll_events as (
    select distinct
        contract_oid,
        payroll_event_external_id as payroll_event_id
    from g2n_items
    minus
    select distinct
        contract_oid,
        payroll_event_id
    from cycle_contracts_employment_payroll_events
),

/* all contracts and cycles will be the union of G2N and employment_payroll_events data  */
all_contracts_in_cycle as (
    select * from cycle_contracts_employment_payroll_events
    union all
    select * from g2n_minus_employment_payroll_events
),

payslips as (
    select
        payslip_id,
        payroll_package_id,
        payroll_event_external_id,
        contract_oid,
        expected_payslips_published_date,
        payslip_status as last_payslip_status,
        payslip_created_at as last_payslip_created_at,
        payslip_published_at as last_payslip_published_at,
        payslip_publishing_status = 'on_time' or payslip_publishing_status = 'early' as is_payslip_published_on_time
    from {{ ref('int_payslip_excl_deelers') }}
    where payslip_deleted_at is null
    qualify row_number() over (partition by payroll_event_external_id, contract_oid order by payslip_created_at desc) = 1
),

payout_requests as (
    select
        pre.payroll_event_id,
        pre.contract_oid,
        pre.payout_request_id,
        pre.payout_package_id,
        pre.third_party_id,
        pre.status as payout_request_status,
        pre.payout_request_payment_timeliness,
        pre.amount as payout_request_amount,
        pre.last_request_created_at,
        pre.last_request_approved_at,
        pre.last_request_payment_done_at,
        pre.payout_request_due_date,
        pp.currency
    from {{ ref('int_payout_requests_enriched') }} as pre
        inner join {{ ref('stg_deel_employment__payout_packages') }} as pp
            on
                pre.payout_package_id = pp.payout_package_id
    where
        pre.payout_request_deleted_at is null
        and pp.deleted_at is null
    -- there are contracts and cycles, specially old cases in years 2022 and 2023, with multiples payout requests. It is in my to do list to deep dive and find a better solution. For now, to unblock, the qualify works
    qualify row_number() over (partition by pre.payroll_event_id, pre.contract_oid order by pre.first_request_created_at desc) = 1
),

/* some cycles, all before Jun/2024 and most part for EOR payroll,
     can have two or more g2n report ID with the cycle official G2N report being the one last updated.
   example: cycle id = clwk6wn0h11yex201ra4hhxsz in May/2024
 */
last_g2n_report_per_cycle as (
    select * from g2n_reports
    -- few cycles could have more than one g2n report, all cases non deleted. Qualify to select the most recent one created as the valid g2n report
    qualify row_number() over (partition by payroll_event_external_id order by g2n_updated_at desc) = 1
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['acc.contract_oid', 'acc.payroll_event_id']) }} as unique_key,
        /* employee / employment fields */
        acc.contract_oid,
        contracts.contract_id,
        epe.employment_payroll_event_id,
        epe.employment_id,
        contracts.worker_profile_id,
        contracts.worker_user_id,
        /* payroll cycle fields */
        acc.payroll_event_id,
        payrolls.payroll_settings_id,
        /* client fields */
        payrolls.payroll_legal_entity_id,
        -- only EOR should have payroll entity <> than client entity
        iff(contracts.contract_type_main = 'eor', client_entity.client_legal_entity_id, payrolls.payroll_legal_entity_id) as client_legal_entity_id,
        payrolls.payroll_organization_id,
        iff(contracts.contract_type_main = 'eor', client_org.organization_id, payrolls.payroll_organization_id) as client_organization_id,
        /* G2N fields */
        g2n_items.g2n_report_id,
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
        payrolls.payroll_settings_name,
        payrolls.payroll_cycle_reference,
        payrolls.cycle_state,
        payrolls.payroll_event_type,
        payrolls.experience_type,
        payrolls.cycle_action_state,
        payrolls.payroll_last_step_state,
        payrolls.payroll_payment_method,
        /* client and payroll entity fields */
        payrolls.payroll_legal_entity_name,
        payrolls.payroll_legal_entity_country_code,
        payroll_org.name as payroll_organization_name,
        iff(contracts.contract_type_main = 'eor', client_entity.client_legal_entity_name, payrolls.payroll_legal_entity_name)
            as client_legal_entity_name,
        iff(contracts.contract_type_main = 'eor', client_entity.client_legal_entity_country, payrolls.payroll_legal_entity_country_code)
            as client_legal_entity_country,
        iff(contracts.contract_type_main = 'eor', client_org.name, payroll_org.name) as client_organization_name,
        /* G2N fields */
        g2nr.g2n_currency_code,
        g2nv.g2n_validation_category,
        /* payout request fields */
        pr.currency as payout_request_currency_code,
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
        g2n_items.net_pay,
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
        pp.payroll_event_external_id is null as is_cycle_missing_payroll_package,
        payrolls.payroll_last_step_state is null and payrolls.experience_type != 'EOR' as is_cycle_missing_payroll_step,
        case
            when payrolls.experience_type in ('PEO', 'GP')
                then coalesce(g2nv.is_contract_in_client_payroll_report, true)
            else false
        end as is_contract_in_client_payroll_report,
        /* client fields */
        /* G2N fields */
        g2nr.g2n_report_id is null as is_cycle_missing_g2n_report,
        g2nr.g2n_report_id is not null and g2nr.has_blocking_errors as has_cycle_g2n_blocking_errors,
        /* payout request fields */
        /* payslips fields */
        coalesce(payslips.is_payslip_published_on_time, false) as is_payslip_published_on_time,

        -- DATES
        /* employee / employment fields */
        /* payroll cycle fields */
        payrolls.cycle_start_date,
        payrolls.cycle_lock_at,
        payrolls.cycle_end_date,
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
        pr.last_request_created_at,
        pr.last_request_approved_at,
        pr.last_request_payment_done_at,
        /* payslips fields */
        payslips.last_payslip_created_at,
        payslips.last_payslip_published_at

    from all_contracts_in_cycle as acc
        inner join {{ ref('int_payroll_events') }} as payrolls
            on acc.payroll_event_id = payrolls.payroll_event_id
        inner join {{ ref('int_contracts') }} as contracts
            on acc.contract_oid = contracts.contract_oid
        left join {{ ref('base_organization') }} as payroll_org
            on payrolls.payroll_organization_id = payroll_org.organization_id
        left join employment_payroll_events as epe
            on
                acc.contract_oid = epe.contract_oid
                and acc.payroll_event_id = epe.payroll_event_id
        left join last_g2n_report_per_cycle as g2nr
            on acc.payroll_event_id = g2nr.payroll_event_external_id
        left join g2n_items
            on
                acc.contract_oid = g2n_items.contract_oid
                and acc.payroll_event_id = g2n_items.payroll_event_external_id
        left join {{ ref('int_deel_employees') }} as deel_contracts
            on contracts.worker_profile_id = deel_contracts.hris_profile_id
        left join payout_requests as pr
            on
                acc.payroll_event_id = pr.payroll_event_id
                and acc.contract_oid = pr.contract_oid
        left join payslips
            on
                acc.payroll_event_id = payslips.payroll_event_external_id
                and acc.contract_oid = payslips.contract_oid
        left join g2n_validations as g2nv
            on
                acc.payroll_event_id = g2nv.payroll_event_external_id
                and acc.contract_oid = g2nv.contract_oid
        left join payroll_packages as pp
            on acc.payroll_event_id = pp.payroll_event_external_id
        left join {{ ref('int_contract_client_entity_scd') }} as client_entity
            on
                acc.contract_oid = client_entity.contract_oid
                -- using lock date since it is the last date in a payroll cycle to make changes that affects payroll
                and payrolls.cycle_lock_at::date between client_entity.effective_from and client_entity.effective_to
        left join {{ ref('int_legal_entity') }} as client_le
            on client_entity.client_legal_entity_id = client_le.legal_entity_id --to get org ID to join with dim_organization
        left join {{ ref('base_organization') }} as client_org
            on client_le.organization_id = client_org.organization_id
    where deel_contracts.engage_org_profile_id is null --PK is null to remove deel employees
)

select *
from final
qualify row_number() over (partition by unique_key order by 1) = 1
