-- int_payslip_enriched.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payslip_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with payslip_datasource as (
    select * from {{ ref('stg_deel_public__payslips') }}
),

/* ----- start of CTEs to improve the data quality of the payslip model ----- */

/* CTE to:
    1. improve data quality for payroll event ID;
    3. get contract ID coalescing fields
*/
payslip_enriched_data as (
    select
        p.* exclude (global_payroll_contract_id, peo_contract_id, hris_contract_id, payroll_event_external_id),
        coalesce(eorc.contract_id, p.global_payroll_contract_id, p.peo_contract_id, p.hris_contract_id) as contract_id,

        --more data completeness after doing the join when comparing with the payslip data source original dimension
        coalesce(p.payroll_event_external_id, pck.payroll_event_external_id) as payroll_event_external_id

    from payslip_datasource as p
        left join {{ ref('stg_deel_public__eor_contracts') }} as eorc -- join to get the contract id for eor contracts
            on p.eor_contract_id = eorc.eor_contract_id
        left join {{ ref('int_payroll_package_enriched') }} as pck -- to get payroll_event_external_id data completeness
            on p.payroll_package_id = pck.payroll_package_id
        left join {{ ref('int_payroll_events') }} as pe
        -- there are records with null event id and not null package id and vice versa
            -- the coalesce is to improve data completeness for payroll event id as FK
            on coalesce(p.payroll_event_external_id, pck.payroll_event_external_id) = pe.payroll_event_id
),

payslip_join_contracts as (
    select
        p.*,
        contracts.contract_oid,
        contracts.contract_type_main,
        contracts.worker_email,

        -- coalesce since there are payslips records without FK contract_id
        coalesce(contracts.is_deel_internal_worker, false) as is_deel_internal_worker
    from payslip_enriched_data as p
        left join {{ ref('int_contracts') }} as contracts
            on p.contract_id = contracts.contract_id
),
/* ----- end of CTEs to improve the data quality of the payslip model ----- */


/* ----- start of CTEs to add business logic to payslip model ----- */
adding_payslip_metadata as (
    select
        payslip_id,
        ai_invalidation_reason:"grossAmountMatches"::boolean as is_gross_amount_matched,
        ai_invalidation_reason:"netPaymentMatches"::boolean as is_net_payment_matched,
        ai_invalidation_reason:"payCycleMatches"::boolean as is_pay_cycle_matched
    from payslip_join_contracts
),

payroll_calendar as (
    select
        payroll_calendar_id,
        payslips_published_date as expected_payslips_published_date
    from {{ ref('stg_deel_employment__payroll_calendar') }}
),

payroll_events as (
    select
        payroll_event_id,
        payroll_calendar_id,
        cycle_start_date,
        cycle_end_date,
        payroll_event_type,
        has_embedded_payroll_enabled
    from {{ ref('int_payroll_events') }}
),

users as (
    select
        user_id,
        email
    from {{ ref('stg_deel_public__users') }}
),

payslip_user_emails as (
    select
        p.payslip_id,
        publisher.email as publisher_user_email,
        uploader.email as uploader_user_email,
        rejector.email as rejector_user_email
    from payslip_join_contracts as p
        left join users as publisher
            on p.publisher_user_id = publisher.user_id
        left join users as uploader
            on p.uploader_user_id = uploader.user_id
        left join users as rejector
            on p.rejected_by_user_id = rejector.user_id
),

payslip_publishing_date_comparison as (
    select
        p.payslip_id,
        p.payslip_published_at,
        payroll_calendar.expected_payslips_published_date,
        datediff(day, p.payslip_published_at, payroll_calendar.expected_payslips_published_date) as payslip_publishing_datediff,
        datediff(day, current_date(), payroll_calendar.expected_payslips_published_date) as days_till_expected_payslip_publishing
    from payslip_join_contracts as p
        inner join payroll_events
            on p.payroll_event_external_id = payroll_events.payroll_event_id
        left join payroll_calendar
            --check another approach for cases where calendar is null
            on payroll_events.payroll_calendar_id = payroll_calendar.payroll_calendar_id
),

payslip_publishing_status as (
    select
        payslip_id,
        case
            when expected_payslips_published_date is null
                then 'missing_calendar'
            when payslip_published_at is null
                then
                    case
                        when days_till_expected_payslip_publishing = 0
                            then 'due_today'
                        when days_till_expected_payslip_publishing < 0
                            then 'overdue'
                        when days_till_expected_payslip_publishing > 0
                            then 'due_later'
                    end
            when payslip_publishing_datediff = 0
                then 'on_time'
            when payslip_publishing_datediff > 0
                then 'early'
            when payslip_publishing_datediff < 0
                then 'late'
        end as payslip_publishing_status
    from payslip_publishing_date_comparison
),

ranked_approvals as (
    select
        payslip_id,
        approver_user_id,
        created_at,
        row_number() over (partition by payslip_id order by created_at asc) as rn_first,
        row_number() over (partition by payslip_id order by created_at desc) as rn_last
    from {{ ref('stg_deel_public__payslip_approvals') }}
),

first_last_approvals as (
    select
        payslip_id,
        max(case when rn_first = 1 then approver_user_id end) as first_approver_user_id,
        max(case when rn_first = 1 then created_at end) as first_approval_at,
        max(case when rn_last = 1 then approver_user_id end) as last_approver_user_id,
        max(case when rn_last = 1 then created_at end) as last_approval_at
    from ranked_approvals
    where
        rn_first = 1
        or rn_last = 1
    group by all
),

payslip_approval as ( -- todo: simplify logic using ctes above
    select
        p.payslip_id,
        listagg(users.email, ' | ') within group (order by payslip_approval.created_at) as list_approver_user_email,
        count(distinct payslip_approval.approver_user_id) as count_payslip_approver,
        min(iff(payslip_approval.approver_user_id < 0, payslip_approval.created_at, null)) as first_bot_approval_at,
        min(iff(payslip_approval.approver_user_id > 0, payslip_approval.created_at, null)) as first_manual_approval_at,
        max(iff(payslip_approval.approver_user_id < 0, payslip_approval.created_at, null)) as last_bot_approval_at,
        max(iff(payslip_approval.approver_user_id > 0, payslip_approval.created_at, null)) as last_manual_approval_at
    from payslip_join_contracts as p
        inner join {{ ref('stg_deel_public__payslip_approvals') }} as payslip_approval
            on p.payslip_id = payslip_approval.payslip_id
        left join users
            on payslip_approval.approver_user_id = users.user_id
    group by p.payslip_id
),

g2n_amount as (
    select
        contract_id,
        contract_oid,
        payroll_event_external_id,
        net_pay
    from {{ ref('int_g2n_items_grouped_by_contracts') }}
),

api_integration as (
    select
        payroll_package_id,
        iff(uploader_id = '-100', true, false) as is_api_integration
    from {{ ref('int_payroll_package_enriched') }}
),

sla_payslip_manual_approval as (
    select
        p.payslip_id,
        p.payslip_uploaded_at > pev.approved_at as is_payslip_upload_after_client_approval,
        p.payslip_uploaded_at,
        pev.approved_at as payroll_event_version_approved_at,
        round(timestampdiff(minute, pev.approved_at, payslip_approval.last_manual_approval_at) / 60, 2) as client_to_manual_approval_hourdiff,
        round(timestampdiff(minute, p.payslip_uploaded_at, payslip_approval.last_manual_approval_at) / 60, 2) as upload_to_manual_approval_hourdiff
    from payslip_join_contracts as p
        inner join payslip_approval
            on p.payslip_id = payslip_approval.payslip_id
        left join {{ ref('int_payroll_package_enriched') }} as pck
            on p.payroll_package_id = pck.payroll_package_id
        left join {{ ref('stg_deel_employment__payroll_event_versions') }} as pev
            on
                pck.payroll_event_external_id = pev.payroll_event_id
                and pck.payroll_event_external_version = pev.version
),
payroll_packages as (
    select 
    distinct
    payroll_package_id,
    auto_publish_settings_id
    from {{ ref('stg_deel_public__payroll_packages') }}
),

final as (
    select
        -- IDs
        payslips.payslip_id,
        payslips.contract_id,
        payslips.contract_oid,
        payslips.eor_contract_id,
        payslips.payroll_package_id,
        payslips.payroll_event_external_id,
        payslips.employee_profile_id,
        payslips.rejected_by_user_id,
        payslips.uploader_user_id,
        payslips.global_payroll_details_id,
        payslips.publisher_user_id,
        fla.first_approver_user_id,
        fla.last_approver_user_id,

        -- Strings
        payslips.contract_type_main,
        payslips.worker_email,
        payroll_events.payroll_event_type,
        payslips.filename,
        payslips.payslip_status,
        publishing_status.payslip_publishing_status,
        payslip_user_emails.publisher_user_email,
        payslip_user_emails.uploader_user_email,
        payslip_user_emails.rejector_user_email,
        payslip_approval.list_approver_user_email,
        payslips.rejected_reason,
        payslips.ai_approval_matched_on,
        first_approver_email.email as first_approver_user_email,
        last_approver_email.email as last_approver_user_email,
        case
            when payslips.payslip_published_at is null then null
            when aut.auto_publish_settings_id is not null AND payslips.publisher_user_id is null then 'AUTO_PUBLISH'
            else 'MANUAL'
        end as payslip_publish_mode,

        -- Numerics
        g2n_amount.net_pay,
        payslip_approval.count_payslip_approver,
        publishing_date.days_till_expected_payslip_publishing,
        publishing_date.payslip_publishing_datediff,

        /* Payslip Approval SLA fields */
        sla.client_to_manual_approval_hourdiff,
        sla.upload_to_manual_approval_hourdiff,
        /*
            the logic for manual approval datadiff was discussed with Natalia Lukianenko, link below:
            https://letsdeel.slack.com/archives/C05BGTUMZ9Q/p1751984981936769?thread_ts=1750253284.583329&cid=C05BGTUMZ9Q
        */
        case
            when
                payslips.contract_type_main = 'gp'
                and sla.client_to_manual_approval_hourdiff >= 0
                and sla.is_payslip_upload_after_client_approval = false
                then sla.client_to_manual_approval_hourdiff
            when
                payslips.contract_type_main = 'gp'
                and (
                    sla.client_to_manual_approval_hourdiff is null
                    or sla.client_to_manual_approval_hourdiff < 0
                    or sla.is_payslip_upload_after_client_approval = true
                )
                then sla.upload_to_manual_approval_hourdiff
            else sla.upload_to_manual_approval_hourdiff
        end as manual_approval_payslip_hours,

        -- Booleans
        api_integration.is_api_integration,
        payroll_events.has_embedded_payroll_enabled,
        payslips.is_payslip_ai_validated,
        metadata.is_gross_amount_matched,
        metadata.is_net_payment_matched,
        metadata.is_pay_cycle_matched,
        payslips.is_deel_internal_worker,

        -- Dates
        publishing_date.expected_payslips_published_date,
        payroll_events.cycle_start_date,
        payroll_events.cycle_end_date,
        payslips.from_date,
        payslips.to_date,

        -- Timestamps
        case
            when
                payslips.contract_type_main = 'gp'
                and sla.client_to_manual_approval_hourdiff >= 0
                and sla.is_payslip_upload_after_client_approval = false
                then sla.payroll_event_version_approved_at
            when
                payslips.contract_type_main = 'gp'
                and (
                    sla.client_to_manual_approval_hourdiff is null
                    or sla.client_to_manual_approval_hourdiff < 0
                    or sla.is_payslip_upload_after_client_approval = true
                )
                then sla.payslip_uploaded_at
            else sla.payslip_uploaded_at
        end as manual_approval_sla_start_at, -- timestamp to indicate the timestamp when the manual approval SLA started, taking bespoke GP logic into account
        payslip_approval.first_bot_approval_at,
        payslip_approval.first_manual_approval_at,
        payslip_approval.last_bot_approval_at,
        payslip_approval.last_manual_approval_at,
        fla.first_approval_at, --TODO: removal, it is covered by first manual and first bot approval
        fla.last_approval_at, --TODO: removal, it is covered by first manual and first bot approval
        payslips.payslip_created_at,
        payslips.payslip_rejected_at,
        payslips.payslip_uploaded_at,
        payslips.payslip_published_at,
        payslips.payslip_updated_at,
        payslips.payslip_deleted_at

    from payslip_join_contracts as payslips
        left join adding_payslip_metadata as metadata
            on payslips.payslip_id = metadata.payslip_id
        left join payslip_publishing_date_comparison as publishing_date
            on payslips.payslip_id = publishing_date.payslip_id
        left join payslip_publishing_status as publishing_status
            on payslips.payslip_id = publishing_status.payslip_id
        left join payslip_approval
            on payslips.payslip_id = payslip_approval.payslip_id
        left join api_integration
            -- N payslips for 1 payslip payroll package
            on payslips.payroll_package_id = api_integration.payroll_package_id
        left join payslip_user_emails
            on payslips.payslip_id = payslip_user_emails.payslip_id
        left join g2n_amount
            -- 1 G2N record per contract per cycle for 1 payslip
            on
                payslips.contract_id = g2n_amount.contract_id
                and payslips.contract_oid = g2n_amount.contract_oid
                and payslips.payroll_event_external_id = g2n_amount.payroll_event_external_id
        left join payroll_events
            -- N payslip for 1 payroll cycle
            on payslips.payroll_event_external_id = payroll_events.payroll_event_id
        left join first_last_approvals as fla
            on payslips.payslip_id = fla.payslip_id
        left join users as first_approver_email
            on fla.first_approver_user_id = first_approver_email.user_id
        left join users as last_approver_email
            on fla.last_approver_user_id = last_approver_email.user_id
        left join sla_payslip_manual_approval as sla
            on payslips.payslip_id = sla.payslip_id
        left join payroll_packages as aut
            on payslips.payroll_package_id = aut.payroll_package_id
)

select *
from final
