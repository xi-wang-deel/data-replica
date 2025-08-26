{% snapshot export__gainsight_events_snapshot %}

{{ config(
    tags = ['gainsight'],
    target_schema = 'export_gainsight',
    unique_key = 'unique_key',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes = true
  )
}}

    with list_of_main_poc as ( -- pulling a list of all main client POCs
        select distinct profile_id
        -- distinct POC profile_id, not tied to the organization
        from {{ ref('stg_deel_public__organization_main_pocs') }}
    ),

    eor_terminations as (
        select
            fc.organization_id,
            fc.client_profile_id as profile_id,
            ft.termination_id as tech_id,
            ft.requester_id,
            fc.contract_oid,
            ft.status,
            ft.type,
            ft.hrx_actionable_step,
            ft.request_step__reason,
            ft.is_sensitive,
            fec.employment_country,
            fec.worker_profile_id as employee_profile_id,
            ft.desired_end_date,
            ft.is_addressable,
            fec.sow_end_date as end_date,
            ft.created_at,
            ft.updated_at
        from
            {{ ref('eor_termination_flows') }} as ft
            inner join {{ ref('dim_eor_contracts') }} as fec
                on ft.eor_contract_id = fec.eor_contract_id
            inner join {{ ref('int_contracts') }} as fc
                on fec.contract_id = fc.contract_id
    ),

    eor_first_time_termination_by_poc as ( -- pulling the first time a main client POC has submitted a contract termination for EOR
        select
            eor.organization_id,
            eor.requester_id as profile_id,
            eor.tech_id,
            eor.created_at,
            eor.is_addressable,
            eor.contract_oid,
            eor.request_step__reason
        from
            eor_terminations as eor
            inner join list_of_main_poc as poc
                on eor.requester_id = poc.profile_id
        where lower(eor.status) != 'cancelled'
        qualify row_number() over (partition by eor.requester_id order by eor.created_at asc) = 1
    ),

    ic_terminations as (
        select
            int_contracts.organization_id,
            int_contracts.client_profile_id as profile_id,
            int_contracts.termination_id as tech_id,
            int_contracts.contract_oid,
            int_contracts.contract_country as country,
            int_contracts.worker_profile_id as contractor_profile_id,
            int_contracts.termination_reason,
            int_contracts.expected_end_date,
            int_contracts.is_termination_addressable as is_addressable,
            int_contracts.is_shielded,
            int_contracts.termination_created_at as created_at,
            peo_contracts.is_sensitive
        from {{ ref('int_contracts') }} as int_contracts
            left join {{ ref('int_peo_contracts') }} as peo_contracts
                on int_contracts.contract_id = peo_contracts.contract_id
        where
            int_contracts.contract_type_main = 'ic'
            and int_contracts.termination_id is not null
            and coalesce(int_contracts.expected_end_date, int_contracts.end_date) is not null -- A termination_id can be assigned even when there's no termination request

    ),

    eor_amendments as (
        select
            fc.organization_id,
            fc.client_profile_id,
            eor.worker_profile_id as profile_id,
            eor_sow.eor_sow_id as tech_id,
            fc.contract_oid,
            eor.employment_country,
            eor_sow.document_type,
            eor_sow.amendment_type,
            iff(fc.client_signed_at is null, 'No', 'Yes') as is_ea_signed,
            eor.start_date,
            eor.created_at,
            fc.client_signed_at,
            eor_sow.created_at as eor_sow_created_at,
            eor_sow.employee_signed_at,
            eor_sow.client_signed_at as eor_sow_client_signed_at
        from
            {{ ref('dim_eor_contracts') }} as eor
            inner join {{ ref('int_contracts') }} as fc
                on eor.contract_id = fc.contract_id
            inner join {{ ref('fact_eor_sow') }} as eor_sow
                on eor.eor_contract_id = eor_sow.eor_contract_id
    ),

    eor_quotes as (
        select
            fc.organization_id,
            fc.client_profile_id,
            fc.contract_id as tech_id,
            fc.contract_oid,
            eor.worker_profile_id as profile_id,
            eor.creator_profile_id,
            cli.name,
            eor.job_title,
            cli.country,
            eor.onboarding_is_cancelled as is_onboarding_cancelled,
            eor.onboarding_cancelled_timestamp as onboarding_cancelled_at,
            eor.cancellation_reason,
            eor.worker_citizen_country as employee_nationality,
            eor.total_deposit_paid_usd,
            iff(eor.has_work_visa, 'Yes', 'No') as has_work_visa,
            eor.start_date,
            eor.quote_requested_at,
            eor.quote_responded_at,
            eor.client_signed_at,
            fc.worker_signed_at as contractor_signed_at,
            eor.first_deposit_paid_at
        from
            {{ ref('dim_eor_contracts') }} as eor
            inner join {{ ref('int_contracts') }} as fc
                on eor.contract_id = fc.contract_id
            inner join {{ ref('dim_profile') }} as cli
                on coalesce(fc.client_profile_id, fc.creator_profile_id) = cli.profile_id
                -- add coalesce here as some eor contracts are not signed during the request period
    ),

    eor_signed as (
        select
            fc.organization_id,
            eor.worker_profile_id as profile_id,
            fc.client_profile_id,
            fc.creator_profile_id,
            fc.contract_id as tech_id,
            fc.contract_oid,
            fc.eor_employee_contract_oid,
            fc.contract_type,
            eor.employment_country,
            datediff('days', eor.start_date, fc.worker_signed_at) as days_to_start,
            fc.worker_signed_at as contractor_signed_at,
            fc.created_at
        from
            {{ ref('dim_eor_contracts') }} as eor
            inner join {{ ref('int_contracts') }} as fc
                on eor.contract_id = fc.contract_id
    ),

    eor_first_time_contract_creation_by_poc as ( -- pulling the first time a main client POC has submitted a contract creation for EOR
        select
            eor.organization_id,
            eor.creator_profile_id as profile_id,
            eor.tech_id,
            eor.contract_oid,
            eor.created_at
        from
            eor_signed as eor
            inner join list_of_main_poc as poc
                on eor.creator_profile_id = poc.profile_id
        qualify row_number() over (partition by eor.creator_profile_id order by eor.created_at asc) = 1
    ),

    peo_first_time_contract_creation_by_poc as ( -- pulling the first time a main client POC has submitted a contract creation for PEO
        select
            peo.organization_id,
            peo.creator_profile_id as profile_id,
            peo.contract_id as tech_id,
            peo.contract_oid,
            peo.created_at
        from
            {{ ref('int_contracts') }} as peo
            inner join list_of_main_poc as poc
                on peo.creator_profile_id = poc.profile_id
        where lower(peo.contract_type_main) = 'peo'
        qualify row_number() over (partition by peo.creator_profile_id order by peo.created_at asc) = 1
    ),

    employee_agreement as (
        select
            fc.organization_id,
            eor.worker_profile_id as profile_id,
            fc.client_profile_id,
            fc.eor_employee_contract_id as tech_id,
            fc.eor_employee_contract_oid as contract_oid,
            cs.contract_type,
            cs.status,
            eor.worker_citizen_country as employee_nationality,
            eor.employment_country,
            eor.total_deposit_paid_usd,
            eor.start_date,
            cs.updated_at
        from
            {{ ref('contract_snapshot') }} as cs
            inner join {{ ref('dim_eor_contracts') }} as eor
                on cs.contract_id = eor.contract_id
            inner join {{ ref('int_contracts') }} as fc
                on eor.contract_id = fc.eor_employee_contract_id
        qualify row_number() over (partition by cs.contract_id order by cs.dbt_valid_from) = 1
    ),

    last_month_churned as (
        select
            organization_id,
            reporting_month
        from
            {{ ref('int_retention_organization_monthly') }}
        where
            reporting_month = dateadd(month, -1, date_trunc('month', current_date))
            and is_churned_end_of_month
    ),

    returned_this_month as (
        select
            organization_id,
            reporting_month
        from
            {{ ref('int_retention_organization_monthly') }}
        where
            reporting_month = date_trunc('month', current_date)
            and saas_revenue_activity_type in ('return', 'win_back')
    ),

    organization_churn_and_return as (
        select
            rt.organization_id,
            (replace(rt.reporting_month, '-') || rt.organization_id)::int as tech_id,
            rt.reporting_month as analysed_month,
            lm.reporting_month as prev_org_churn_month,
            true as churned_and_returned
        from last_month_churned as lm
            inner join returned_this_month as rt
                on lm.organization_id = rt.organization_id
    ),

    accounting_integration_pending as (
        select
            organization_id,
            creator_profile_id as profile_id,
            integration_id as tech_id,
            integration_name,
            integration_category,
            integration_created_at
        from {{ ref('stg_deel_accounting__integrations') }}
        where
            integration_status = 'ready'
            and is_auto_sync_enabled = false -- checks that all 3 product types (eor, ic & shield) have flag set to disabled
            and integration_created_at >= current_date - interval '2 days'
            and integration_created_at <= current_date - interval '1 day'
            and is_fivetran_deleted = false

    ),

    hris_pto_integration_pending as (
        select
            organization_id,
            creator_profile_id as profile_id,
            (regexp_replace(to_time(created_at), '[^0-9_]') || profile_id)::int as tech_id, -- due to snapshot having tech id as int, we utilize this field as a unique identifier
            integration_id,
            type as integration_type,
            created_at as integration_created_at,
            coalesce(settings:timeOffPlugin:isEnabled::boolean, false) as is_timeoff_plugin_enabled, -- definition differs from stg model
            coalesce(settings:timeOffGPPlugin:isEnabled::boolean, false) as is_timeoff_gp_plugin_enabled -- definition differs from stg model
        from {{ ref('stg_deel_hr__integrations') }}
        /*
         * There is a central source table storing all types of integrations - stg_deel_integrations__integrations_base.
         * This central table serves most analytics use cases.
         * However, the activation definition does not necessary mean that the plugins we watch for were activated.
         * This information can only be derived from integration settings, which are available in stg_deel_hr__integrations.
         *
         * The reason for deriving the definitions from integration settings here and not in stg_deel_hr__integrations
         * is a deviation in the conditions and legacy model definitions.
         *
         * To do: Once stg_deel_hr__integrations undergoes revision, please take into account the metrics from this cte.
         */
        where
            integration_type in ('bamboohr', 'hibob', 'workday', 'personio') -- definition differs from stg model
            and integration_created_at >= current_date - interval '2 days'
            and integration_created_at <= current_date - interval '1 day'
            and status = 'ready'
            and is_timeoff_plugin_enabled = false
            and is_timeoff_gp_plugin_enabled = false
            and deleted_at is null

    ),

    sso_integration_pending as (
        select
            organization_id,
            null as profile_id,
            integration_id as tech_id,
            integration_name,
            integration_type,
            integration_created_at
        from {{ ref('int_integration_schemas_mapped') }}
        where
            is_active = true
            and integration_name in ('saml 2.0 connect', 'openid connect')
            and integration_created_at >= current_date - interval '2 days'
            and integration_created_at <= current_date - interval '1 day'
            and is_sso_plugin_enabled = false
            and integration_deleted_at is null

    ),

    gp_document_download as (
        select
            organization_id,
            profile_id,
            (profile_id || replace(to_char(event_at, 'MI:SS:FF3'), ':'))::int as tech_id,
            event_at::date as event_date,
            count(*) as num_of_downloads,
            max(event_at::timestamp_tz) as timestamp
        from {{ ref('int_amplitude_events') }}
        where
            lower(event_type) in ('gp payment - download', 'gp reports - download', 'gp payroll - download report')
            and is_deel_internal = false
            and event_at::date = current_date - interval '1 day' -- look into previous complete day
        group by all

    ),

    gp_pending_deactivation as (
        select
            gp_entities.organization_id,
            (gp_entities.payroll_legal_entity_id || replace(gp_entities.gp_hard_churn_date, '-'))::int as tech_id,
            gp_entities.gp_hard_churn_date,
            gp_entities.payroll_legal_entity_id,
            gp_entities.legal_entity_name,
            gp_entities.is_gp_hard_churn,
            gp_entities.is_payroll_entity_setting_active,
            payroll_settings.deactivation_reason,
            payroll_settings.deactivation_subreason,
            payroll_settings.deactivated_at::date as deactivated_date,
            payroll_settings.live_entities_at_deactivation
        from {{ ref('dim_gp_entities') }} as gp_entities
            left join {{ ref('dim_payroll_settings') }} as payroll_settings
                on gp_entities.payroll_legal_entity_id = payroll_settings.payroll_legal_entity_id
        where
            gp_entities.is_gp_hard_churn = true -- GP entity that hasn't approved their payroll for two consecutive months or is deactivated
            and gp_entities.is_payroll_entity_setting_active = true -- GP entity not deactivated
            and gp_entities.organization_id not in (64628, 66092, 61108)
            and gp_entities.has_embedded_payroll_enabled = false
            and gp_entities.is_soft_gp_enabled = false
        -- taking only the latest deactivation event per payroll_legal_entity_id
        qualify (row_number() over (partition by payroll_settings.payroll_legal_entity_id order by payroll_settings.deactivated_at desc)) = 1
    ),

    deel_ai_1_star_rating as (
        select
            organization_id,
            conversation_content_id as tech_id,
            created_at,
            profile_id,
            question,
            answer,
            feedback_score,
            user_category,
            user_type
        from {{ ref('fact_deel_ai_conversations') }}
        where
            organization_id != 0 -- the 0 is generally for workers we only need clients 
            and lower(user_category) like '%client%'
            and lower(user_type) != 'support_user'
            and feedback_score = 1
    ),

    client_moving_to_own_entity as (
        select
            organization_id,
            (organization_id || replace(created_at::date, '-'))::int as tech_id,
            signal_id,
            signal_name,
            unit_details as contract_oid_list,
            created_at
        from {{ ref('eor_product_signals') }}
        where lower(signal_name) = 'temporary eor quote requested while client opens entity'
    ),

    base_overdue_events as (
        -- select only the payrolls from GP that have are payroll entity setting active
        select
            pc.*,
            ent.legal_entity_name
        from
            {{ ref('fact_payroll_cycles') }} as pc
            left join {{ ref('dim_gp_entities') }} as ent
                on pc.payroll_legal_entity_id = ent.payroll_legal_entity_id
        where
            pc.experience_type = 'GP'
            and ent.is_payroll_entity_setting_active = true
    ),

    split_overdue_events as (
        select
            -- submission event
            payroll_legal_entity_id as entity_id,
            organization_id,
            legal_entity_name,
            payroll_legal_entity_country_code as country,
            date_trunc('day', expected_payroll_submission_date) as timestamp,
            expected_payroll_submission_date::date + interval '1 day' as expected_date,
            has_submission_milestone_overdue as is_overdue,
            abs(days_till_expected_payroll_submission) as days_till_event,
            'GP Submission' as milestone_type
        from base_overdue_events
        -- removing future events
        where expected_payroll_submission_date <= current_date

        union all

        select
            -- approval event
            payroll_legal_entity_id as entity_id,
            organization_id,
            legal_entity_name,
            payroll_legal_entity_country_code as country,
            date_trunc('day', expected_payroll_approval_date) as timestamp,
            expected_payroll_approval_date::date + interval '1 day' as expected_date,
            has_approval_milestone_overdue as is_overdue,
            abs(days_till_expected_payroll_approval) as days_till_event,
            'GP Approval' as milestone_type
        from base_overdue_events
        -- removing future events
        where expected_payroll_approval_date <= current_date

        union all

        select
            -- payment receipt event
            payroll_legal_entity_id as entity_id,
            organization_id,
            legal_entity_name,
            payroll_legal_entity_country_code as country,
            date_trunc('day', expected_payment_receipt_date) as timestamp,
            expected_payment_receipt_date::date + interval '1 day' as expected_date,
            has_payment_milestone_overdue as is_overdue,
            abs(days_till_expected_payment_receipt_date) as days_till_event,
            'GP Payment Receipt' as milestone_type
        from base_overdue_events
        -- removing future events
        where expected_payment_receipt_date <= current_date
    ),

    ordered_events as (
        select
            *,
            lag(is_overdue) over (
                partition by entity_id, organization_id, milestone_type order by expected_date asc
            ) as prev_is_overdue
        from split_overdue_events
    ),

    consecutive_events as (
        -- Check to validate if there are two consecutive overdue events
        select
            *,
            coalesce(
                is_overdue = true and prev_is_overdue = true, false
            ) as is_consecutive_overdue,
            min(abs(days_till_event)) over (
                partition by entity_id, organization_id, milestone_type
            ) as days_late
        from ordered_events
    ),

    filter_overdue_events as (
        select *
        from consecutive_events
        where
            is_consecutive_overdue = true
            and days_late > 3
    ),

    grouped_milestones as (
        select
            organization_id,
            timestamp,
            expected_date,
            listagg(entity_id, ', ') within group (order by expected_date) as list_of_entities,
            listagg(country, ', ') within group (order by expected_date) as list_of_countries,
            listagg(legal_entity_name, ', ') within group (order by expected_date) as list_of_entitiy_names,
            listagg(milestone_type, ', ') within group (order by expected_date) as list_of_milestone_overdue,
            (replace(expected_date, '-') || organization_id)::int as tech_id
        from filter_overdue_events
        group by 1, 2, 3
    ),

    zendesk_tickets as (
        select
            -- Primary Key
            tickets.ticket_id,
            -- IDs
            tickets.organization_id,
            tickets.ticket_linked_organization_id,
            (replace(tickets.created_at::date, '-') || tickets.ticket_id)::int as tech_id,
            -- Strings
            tickets.subject,
            tickets.description,
            tickets.recipient_email,
            tickets.all_comments_list,
            requester.email as requester_email,
            assignee.email as assignee_email,
            -- Booleans
            tickets.inbound_or_outbound,
            -- Timestamps
            tickets.created_at,
            tickets.last_comment_created_at,
            tickets.updated_at as last_updated_at
        from {{ ref('zendesk_support_deel__tickets') }} as tickets
            left join {{ ref('zendesk_support_deel__users') }} as requester
                on tickets.requester_id = requester.user_id
            left join {{ ref('zendesk_support_deel__users') }} as assignee
                on tickets.assignee_id = assignee.user_id
    ),

    us_tax_registrations as (
        select
            dim_legal_entity.organization_id,
            (us_tax.agency_id || us_tax.legal_entity_id || us_tax.entity_registration_id)::int as tech_id,
            us_tax.legal_entity_id,
            us_tax.agency_name,
            us_tax.registration_created_at,
            count(
                case when (us_tax.field_value is not null) then us_tax.field_id end
            ) / nullif(count(us_tax.field_id), 0) as field_completion_rate
        from {{ ref('fact_us_tax_registrations') }} as us_tax
            left join {{ ref('dim_legal_entity') }}
                on us_tax.legal_entity_id = dim_legal_entity.legal_entity_id
            left join {{ ref('dim_gp_entities') }} as dim_gp_entities
                on us_tax.legal_entity_id = dim_gp_entities.payroll_legal_entity_id
        where
            (lower(us_tax.registration_status) != 'terminated' or (us_tax.registration_status) is null)
            and (lower(us_tax.agency_name) != 'us_irs' or (us_tax.agency_name) is null)
            and dim_gp_entities.first_regular_payroll_cycle_completed_at::date < current_date()
        group by 1, 2, 3, 4, 5
    ),

    peo_state_registration_orgs as (
        select *
        from {{ ref('dim_organization') }}
        where
            total_contracts_ever > 0  -- in BI show only organizations with at least 1 contract or SF account
            or account_id is not null
            or is_deel_it_enabled  -- Historic Hofy customers won't have contracts but still have revenue
    ),

    peo_state_registration as (
        select
            fledr.organization_id,
            org.name as organization_name,
            fledr.legal_entity_document_requirements_name as document_required,
            fledr.updated_at as timestamp,
            fledr.status as status,
            fledr.legal_entity_id,
            replace(fledr.updated_at::date, '-') as date,
            (fledr.organization_id || fledr.legal_entity_document_requirement_id || fledr.legal_entity_id || date)::int as tech_id
        from peo_state_registration_orgs as org
            left join {{ ref('dim_legal_entity') }} as dle
                on org.organization_id = dle.organization_id
            left join {{ ref('fact_legal_entity_document_requests') }} as fledr
                on dle.legal_entity_id = fledr.legal_entity_id
        where
            org.is_deel_peo_enabled
            and fledr.legal_entity_document_requirements_product_type = 'PEO'
            and fledr.organization_id is not null
            and fledr.status in ('REJECTED', 'REQUESTED')
    ),

    gsc_churn_project as (
        select
            t.organization_id,
            date_trunc('minute', t.process_completed_at) as process_completed_at,
            t.is_all_tasks_completed_without_churn_reason,
            t.is_churn_reason_completed,
            f.value as gsid,
            row_number() over (partition by t.organization_id order by t.process_completed_at) as row_num
        from {{ ref('int_workbench_gainsight_tasks') }} as t,
            lateral flatten(input => gsid) as f
    ),

    payroll_cycle as (
        -- event to flag if an organizations created more than 10 support cases per cycle
        select
            date_trunc('month', fpc.cycle_end_date) as cycle_end_month,
            fpp.client_organization_name as organization_name,
            fpp.client_organization_id as organization_id,
            count(
                distinct
                case
                    when
                        not fosc.is_outbound
                        and fosc.final_group_category = 'Payroll'
                        then fosc.support_case_id
                end
            ) as total_inbound_payroll_support_cases
        from {{ ref('fact_payroll_cycles') }} as fpc
            left join {{ ref('fact_payroll_processing') }} as fpp
                on fpc.payroll_event_id = fpp.payroll_event_id
            left join {{ ref('fact_ops_support_cases') }} as fosc
                on
                    fpc.payroll_event_id = fosc.payroll_event_id
                    and fpp.client_organization_id = fosc.organization_id
        where
            fpc.cycle_state = 'CLOSED'
            and fpc.payroll_event_type = 'REGULAR'
        group by 1, 2, 3
        having total_inbound_payroll_support_cases >= 10
    ),

    client_with_rerun as (
        select
            dge.legal_entity_name,
            dge.organization_id,
            dge.payroll_legal_entity_id as legal_entity_id,
            fpc.cycle_start_date,
            regexp_replace(fgr.unique_key, '[^0-9_]') as tech_id,
            case
                when fgr.is_change_charged then 'Client Driven'
                else 'Deel Driven'
            end as rerun_driver,
            fgr.cycle_change_reason,
            fgr.change_reason_detail
        from {{ ref('fact_payroll_cycles') }} as fpc
            left join {{ ref('dim_gp_entities') }} as dge
                on fpc.payroll_legal_entity_id = dge.payroll_legal_entity_id
            left join {{ ref('fact_gp_reruns') }} as fgr
                on fpc.payroll_event_id = fgr.payroll_event_id
        where
            date_trunc('month', fpc.cycle_start_date) = dateadd('month', -1, date_trunc('month', current_date()))
            and fgr.payroll_event_id is not null
    ),

    payroll_cycle_quality_pct as (
        select
            payroll_event_id,
            contract_payroll_quality_v2 as payroll_cycle_quality,
            count(distinct contract_oid) as count_contracts,
            count_contracts / sum(count_contracts) over (partition by payroll_event_id) as quality_pct
        from {{ ref('rpt_payroll_quality_by_contract') }}
        where
            net_pay > 0
            and net_pay is not null
        group by 1, 2
    ),

    payroll_cycle_quality as (
        select
            payroll_event_id,
            payroll_cycle_quality
        from payroll_cycle_quality_pct
        qualify row_number() over (partition by payroll_event_id order by quality_pct desc) = 1
    ),

    bad_payroll_cycle_quality as (
        select
            fpc.organization_id,
            org.name as company_name,
            fpc.payroll_legal_entity_id as legal_entity_id,
            fpc.payroll_submission_datediff,
            fpc.payroll_current_version,
            fpc.cycle_end_date::date as cycle_end_date,
            (
                fpc.organization_id || legal_entity_id || abs(coalesce(fpc.payroll_submission_datediff, 0)
                ) || coalesce(fpc.payroll_current_version, 0) || replace(cycle_end_date, '-')
            )::int as tech_id,
            count(distinct fpsc.support_case_id) as count_support_cases,
            array_agg(fpsc.support_case_id) within group (order by fpsc.support_case_id) as support_cases_ids -- order to avoid dummy updates
        from {{ ref('fact_payroll_cycles') }} as fpc
            left join {{ ref('dim_organization') }} as org
                on fpc.organization_id = org.organization_id
            left join {{ ref('fact_ops_support_cases') }} as fpsc
                on
                    fpc.payroll_event_id = fpsc.payroll_event_id
                    and org.organization_id = fpsc.organization_id
            left join payroll_cycle_quality as pcq
                on fpc.payroll_event_id = pcq.payroll_event_id
        -- only bad payroll cycle quality
        where
            pcq.payroll_cycle_quality = 'bad'
            and cycle_end_date <= current_date
            and cycle_end_date >= current_date - interval '1 month' -- only show last month's bad payroll cycles
        group by 1, 2, 3, 4, 5, 6, 7
    ),

    -----------------------
    -----------------------

    final as (

        -- Termination events
        select
            'IC Addressable Termination Requested' as event,
            it.created_at::timestamp_tz as timestamp,
            it.organization_id,
            it.profile_id,
            it.tech_id,
            null as events_count,
            'https://admin.deel.network/contracts/' || it.contract_oid || '/profile' as admin_link,
            object_construct(
                'Date Requested', it.created_at::date,
                'Country', it.country,
                'Contractor Profile ID', it.contractor_profile_id,
                'Contract OID', it.contract_oid,
                'Termination Reason', it.termination_reason,
                'Completion Date', it.expected_end_date,
                'Sensitive Termination', it.is_sensitive
            ) as meta_data
        from ic_terminations as it
        where
            it.is_addressable = true
            and it.is_shielded = false

        union all

        select
            'IC Non-Addressable Termination Requested' as event,
            it.created_at::timestamp_tz as timestamp,
            it.organization_id,
            it.profile_id,
            it.tech_id,
            null as events_count,
            'https://admin.deel.network/contracts/' || it.contract_oid || '/profile' as admin_link,
            object_construct(
                'Date Requested', it.created_at::date,
                'Country', it.country,
                'Contractor Profile ID', it.contractor_profile_id,
                'Contract OID', it.contract_oid,
                'Termination Reason', it.termination_reason,
                'Completion Date', it.expected_end_date,
                'Sensitive Termination', it.is_sensitive
            ) as meta_data
        from ic_terminations as it
        where
            it.is_addressable = false
            and it.is_shielded = false

        union all

        select
            'Shield Addressable Termination Requested' as event,
            it.created_at::timestamp_tz as timestamp,
            it.organization_id,
            it.profile_id,
            it.tech_id,
            null as events_count,
            'https://admin.deel.network/contracts/' || it.contract_oid || '/profile' as admin_link,
            object_construct(
                'Date Requested', it.created_at::date,
                'Country', it.country,
                'Contractor Profile ID', it.contractor_profile_id,
                'Contract OID', it.contract_oid,
                'Termination Reason', it.termination_reason,
                'Completion Date', it.expected_end_date,
                'Sensitive Termination', it.is_sensitive
            ) as meta_data
        from ic_terminations as it
        where
            it.is_addressable = true
            and it.is_shielded = true

        union all

        select
            'Shield Non-Addressable Termination Requested' as event,
            it.created_at::timestamp_tz as timestamp,
            it.organization_id,
            it.profile_id,
            it.tech_id,
            null as events_count,
            'https://admin.deel.network/contracts/' || it.contract_oid || '/profile' as admin_link,
            object_construct(
                'Date Requested', it.created_at::date,
                'Country', it.country,
                'Contractor Profile ID', it.contractor_profile_id,
                'Contract OID', it.contract_oid,
                'Termination Reason', it.termination_reason,
                'Completion Date', it.expected_end_date,
                'Sensitive Termination', it.is_sensitive
            ) as meta_data
        from ic_terminations as it
        where
            it.is_addressable = false
            and it.is_shielded = true

        union all

        select
            'EOR Addressable Termination Requested' as event,
            et.created_at::timestamp_tz as timestamp,
            et.organization_id,
            et.profile_id,
            et.tech_id,
            null as events_count,
            'https://admin.deel.network/eor/termination_v3/' || et.tech_id || '/requested' as admin_link,
            object_construct(
                'Date Requested', et.created_at::date,
                'Desired End Date', et.desired_end_date::date,
                'Country', et.employment_country,
                'Employee Profile ID', et.employee_profile_id,
                'Contract OID', et.contract_oid,
                'Ending Type', et.type,
                'Termination Reason', et.request_step__reason,
                'Sensitive Termination', et.is_sensitive
            ) as meta_data
        from eor_terminations as et
        where et.is_addressable = true

        union all

        select
            'EOR Non-Addressable Termination Requested' as event,
            et.created_at::timestamp_tz as timestamp,
            et.organization_id,
            et.profile_id,
            et.tech_id,
            null as events_count,
            'https://admin.deel.network/eor/termination_v3/' || et.tech_id || '/requested' as admin_link,
            object_construct(
                'Date Requested', et.created_at::date,
                'Desired End Date', et.desired_end_date::date,
                'Country', et.employment_country,
                'Employee Profile ID', et.employee_profile_id,
                'Contract OID', et.contract_oid,
                'Ending Type', et.type,
                'Termination Reason', et.request_step__reason,
                'Sensitive Termination', et.is_sensitive
            ) as meta_data
        from eor_terminations as et
        where et.is_addressable = false

        union all

        select
            'EOR Termination Awaiting EX Actions' as event,
            et.updated_at::timestamp_tz as timestamp,
            et.organization_id,
            et.profile_id,
            et.tech_id,
            null as events_count,
            'https://admin.deel.network/eor/termination_v3/' || et.tech_id || '/requested' as admin_link,
            object_construct(
                'Date Requested', et.created_at::date,
                'Desired End Date', et.desired_end_date::date,
                'Ending Type', et.type,
                'Country', et.employment_country,
                'Employee Profile ID', et.employee_profile_id,
                'Contract OID', et.contract_oid,
                'Sensitive Termination', et.is_sensitive
            ) as meta_data
        from eor_terminations as et
        where et.hrx_actionable_step = 'AWAITING_EX_REVIEW'

        union all

        select
            'EOR Termination Completed' as event,
            et.updated_at::timestamp_tz as timestamp,
            et.organization_id,
            et.profile_id,
            et.tech_id,
            null as events_count,
            'https://admin.deel.network/eor/termination_v3/' || et.tech_id || '/requested' as admin_link,
            object_construct(
                'Date Requested', et.created_at::date,
                'Ending Type', et.type,
                'Country', et.employment_country,
                'Actual End Date', et.end_date::date,
                'Employee Profile ID', et.employee_profile_id,
                'Contract OID', et.contract_oid,
                'Sensitive Termination', et.is_sensitive
            ) as meta_data
        from eor_terminations as et
        where et.status = 'COMPLETED'

        union all

        select
            'EOR Termination Cancelled' as event,
            et.updated_at::timestamp_tz as timestamp,
            et.organization_id,
            et.profile_id,
            et.tech_id,
            null as events_count,
            'https://admin.deel.network/eor/termination_v3/' || et.tech_id || '/requested' as admin_link,
            object_construct(
                'Date Requested', et.created_at::date,
                'Ending Type', et.type,
                'Country', et.employment_country,
                'Employee Profile ID', et.employee_profile_id,
                'Contract OID', et.contract_oid,
                'Sensitive Termination', et.is_sensitive
            ) as meta_data
        from eor_terminations as et
        where et.status = 'CANCELLED'

        union all

        -- EOR Amendments
        select
            'EOR Amendment Requested' as event,
            ea.eor_sow_created_at::timestamp_tz as timestamp,
            ea.organization_id,
            ea.client_profile_id as profile_id,
            ea.tech_id,
            null as events_count,
            'https://admin.deel.network/eor/' || ea.tech_id || '/amendment' as admin_link,
            object_construct(
                'Document Type', ea.document_type,
                'Amendment Type', ea.amendment_type,
                'Employee Profile ID', ea.profile_id,
                'Contract OID', ea.contract_oid,
                'Employment Country', ea.employment_country,
                'Start Date', ea.start_date::date,
                'Is EA Signed?', ea.is_ea_signed
            ) as meta_data
        from eor_amendments as ea
        where ea.eor_sow_created_at is not null

        union all

        select
            'EOR Amendment Signed by Client' as event,
            ea.eor_sow_client_signed_at::timestamp_tz as timestamp,
            ea.organization_id,
            ea.client_profile_id as profile_id,
            ea.tech_id,
            null as events_count,
            'https://admin.deel.network/eor/' || ea.tech_id || '/amendment' as admin_link,
            object_construct(
                'Document Type', ea.document_type,
                'Amendment Type', ea.amendment_type,
                'Employee Profile ID', ea.profile_id,
                'Contract OID', ea.contract_oid,
                'Employment Country', ea.employment_country,
                'Amendment Requested Date', ea.created_at::date,
                'Is EA Signed?', ea.is_ea_signed
            ) as meta_data
        from eor_amendments as ea
        where ea.eor_sow_client_signed_at is not null

        union all

        select
            'EOR Amendment Signed by Employee' as event,
            ea.employee_signed_at::timestamp_tz as timestamp,
            ea.organization_id,
            ea.client_profile_id as profile_id,
            ea.tech_id,
            null as events_count,
            'https://admin.deel.network/eor/' || ea.tech_id || '/amendment' as admin_link,
            object_construct(
                'Document Type', ea.document_type,
                'Amendment Type', ea.amendment_type,
                'Employee Profile ID', ea.profile_id,
                'Contract OID', ea.contract_oid,
                'Employment Country', ea.employment_country,
                'Amendment Requested Date', ea.created_at::date,
                'Is EA Signed?', ea.is_ea_signed
            ) as meta_data
        from eor_amendments as ea
        where ea.employee_signed_at is not null

        union all

        -- EOR Qoutes
        select
            'EOR Quote Request' as event,
            eq.quote_requested_at::timestamp_tz as timestamp,
            eq.organization_id,
            eq.client_profile_id as profile_id,
            eq.tech_id,
            null as events_count,
            'https://admin.deel.network/contracts/' || eq.contract_oid || '/profile' as admin_link,
            object_construct(
                'EOR Quote Requested', eq.quote_requested_at,
                'Client Profile ID', eq.client_profile_id,
                'Job Title', eq.job_title,
                'Client Country', eq.country,
                'Employee Nationality', eq.employee_nationality,
                'Employee Profile ID', eq.profile_id,
                'Contract OID', eq.contract_oid,
                'Start Date', eq.start_date::date,
                'Visa (yes/no)', eq.has_work_visa
            ) as meta_data
        from eor_quotes as eq
        where eq.quote_requested_at is not null

        union all

        select
            'EOR Contract Cancellation' as event,
            eq.onboarding_cancelled_at::timestamp_tz as timestamp,
            eq.organization_id,
            eq.client_profile_id as profile_id,
            eq.tech_id,
            null as events_count,
            'https://admin.deel.network/contracts/' || eq.contract_oid || '/profile' as admin_link,
            object_construct(
                'Client Profile ID', eq.client_profile_id,
                'Client Country', eq.country,
                'Employee Nationality', eq.employee_nationality,
                'Employee Profile ID', eq.profile_id,
                'Contract OID', eq.contract_oid,
                'Cancellation Reason', eq.cancellation_reason
            ) as meta_data
        from eor_quotes as eq
        where eq.onboarding_cancelled_at is not null

        union all

        select
            'EOR Quote Signed' as event,
            coalesce(eq.quote_responded_at, eq.contractor_signed_at)::timestamp_tz as timestamp,
            eq.organization_id,
            eq.client_profile_id as profile_id,
            eq.tech_id,
            null as events_count,
            'https://admin.deel.network/contracts/' || eq.contract_oid || '/profile' as admin_link,
            object_construct(
                'Client Profile ID', eq.client_profile_id,
                'EOR Quote Requested', eq.quote_requested_at,
                'Client Country', eq.country,
                'Employee Nationality', eq.employee_nationality,
                'Employee Profile ID', eq.profile_id,
                'Contract OID', eq.contract_oid
            ) as meta_data
        from eor_quotes as eq
        where
            coalesce(eq.quote_responded_at, eq.contractor_signed_at) is not null
            and eq.client_profile_id is not null

        union all

        select
            'EOR Deposit Paid' as event,
            eq.first_deposit_paid_at::timestamp_tz as timestamp,
            eq.organization_id,
            eq.client_profile_id as profile_id,
            eq.tech_id,
            null as events_count,
            'https://admin.deel.network/contracts/' || eq.contract_oid || '/profile' as admin_link,
            object_construct(
                'Client Profile ID', eq.client_profile_id,
                'EOR Quote Requested', eq.quote_requested_at,
                'Client Country', eq.country,
                'Deposit Amount', eq.total_deposit_paid_usd,
                'Employee Profile ID', eq.profile_id,
                'Contract OID', eq.contract_oid
            ) as meta_data
        from eor_quotes as eq
        where
            eq.first_deposit_paid_at is not null
            and eq.client_profile_id is not null

        union all

        select
            'EOR Quote Requested but not accepted after 5 days' as event,
            dateadd(day, 5, eq.quote_requested_at)::timestamp_tz as timestamp,
            eq.organization_id,
            eq.creator_profile_id as profile_id,
            eq.tech_id,
            null as events_count,
            'https://admin.deel.network/contracts/' || eq.contract_oid || '/profile' as admin_link,
            object_construct(
                'EOR Quote Requested', eq.quote_requested_at,
                'Client Profile ID', eq.client_profile_id,
                'Job Title', eq.job_title,
                'Client Country', eq.country,
                'Employee Nationality', eq.employee_nationality,
                'Employee Profile ID', eq.profile_id,
                'Contract OID', eq.contract_oid,
                'Start Date', eq.start_date::date,
                'Visa (yes/no)', eq.has_work_visa
            ) as meta_data
        from eor_quotes as eq
        where
            eq.quote_requested_at is not null
            and datediff(day, eq.quote_requested_at, current_timestamp) > 5
            and eq.client_signed_at is null

        union all

        -- Misc
        select
            'EOR Employee Signed' as event,
            es.contractor_signed_at::timestamp_tz as timestamp,
            es.organization_id,
            es.client_profile_id as profile_id,
            es.tech_id,
            null as events_count,
            'https://admin.deel.network/contracts/' || es.eor_employee_contract_oid || '/profile' as admin_link,
            object_construct(
                'Employee Profile ID', es.profile_id,
                'Contract OID', es.eor_employee_contract_oid,
                'Employment Country', es.employment_country,
                'Days to Start', es.days_to_start
            ) as meta_data
        from eor_signed as es
        where
            es.contract_type = 'eor'
            and es.contractor_signed_at is not null

        union all

        select
            'EA Sent to EOR Employee' as event,
            eag.updated_at::timestamp_tz as timestamp,
            eag.organization_id,
            eag.client_profile_id as profile_id,
            eag.tech_id,
            null as events_count,
            'https://admin.deel.network/contracts/' || eag.contract_oid || '/profile' as admin_link,
            object_construct(
                'Employee Profile ID', eag.profile_id,
                'Contract OID', eag.contract_oid,
                'Employment Country', eag.employment_country,
                'Deposit Amount', eag.total_deposit_paid_usd,
                'Start Date', eag.start_date::date
            ) as meta_data
        from employee_agreement as eag
        where
            eag.contract_type = 'employee'
            and eag.status = 'waiting_for_employee_sign'

        union all

        select
            'Organization Return After Churn' as event,
            ocr.analysed_month::timestamp_tz as timestamp,
            ocr.organization_id,
            null as profile_id,
            ocr.tech_id,
            null as events_count,
            'https://admin.deel.network/organizations/' || ocr.organization_id || '/overview' as admin_link,
            object_construct(
                'Returning Month', ocr.analysed_month,
                'Previous Churn Month', ocr.prev_org_churn_month
            ) as meta_data
        from organization_churn_and_return as ocr

        union all

        select
            'Accounting Integration Configuration Pending' as event,
            current_timestamp as timestamp,
            organization_id,
            profile_id,
            tech_id,
            null as events_count,
            'https://admin.deel.network/users/' || profile_id || '/profile' as admin_link,
            object_construct(
                'Integration Name', integration_name,
                'Integration Category', integration_category,
                'Integration Creation Timestamp', integration_created_at
            ) as meta_data
        from accounting_integration_pending

        union all

        select
            'HRIS PTO Integration Configuration Pending' as event,
            current_timestamp as timestamp,
            organization_id,
            profile_id,
            tech_id,
            null as events_count,
            'https://admin.deel.network/users/' || profile_id || '/profile' as admin_link,
            object_construct(
                'Integration Type', integration_type,
                'Integration Creation Timestamp', integration_created_at,
                'Integration ID', integration_id
            ) as meta_data
        from hris_pto_integration_pending

        union all

        select
            'SSO Integration Configuration Pending' as event,
            current_timestamp as timestamp,
            organization_id,
            profile_id,
            tech_id,
            null as events_count,
            'https://admin.deel.network/organizations/' || organization_id || '/overview' as admin_link,
            object_construct(
                'Integration Name', integration_name,
                'Integration Type', integration_type,
                'Integration Creation Timestamp', integration_created_at
            ) as meta_data
        from sso_integration_pending

        union all

        select
            'GP Entity Document Download' as event,
            timestamp,
            organization_id,
            profile_id,
            tech_id,
            num_of_downloads as events_count,
            'https://admin.deel.network/organizations/' || organization_id || '/overview' as admin_link,
            object_construct(
                'Event Date', event_date
            ) as meta_data
        from gp_document_download

        union all

        select
            'GP Pending Deactivation' as event,
            current_timestamp as timestamp,
            organization_id,
            null as profile_id,
            tech_id,
            null as events_count,
            'https://admin.deel.network/organizations/' || organization_id || '/overview' as admin_link,
            object_construct(
                'Payroll Legal Entity Id', payroll_legal_entity_id,
                'Legal Entity Name', legal_entity_name,
                'Is GP Hard Churn', is_gp_hard_churn,
                'Is Payroll Entity Setting Active', is_payroll_entity_setting_active,
                'GP Hard Churn Date', gp_hard_churn_date,
                'Deactivation Reason', deactivation_reason,
                'Deactivation Subreason', deactivation_subreason,
                'Deactivated Date', deactivated_date,
                'Live entities at Deactivation', live_entities_at_deactivation
            ) as meta_data
        from gp_pending_deactivation

        union all

        select
            '1 Star Rating Recorded on Deel AI' as event,
            created_at::timestamp_tz as timestamp,
            organization_id,
            try_to_number(profile_id) as profile_id,
            tech_id,
            null as events_count,
            'https://admin.deel.network/organizations/' || organization_id || '/overview' as admin_link,
            object_construct(
                'Question', question,
                'Answer', answer,
                'Feedback Score', feedback_score,
                'User Category', user_category,
                'User Type', user_type
            ) as meta_data
        from deel_ai_1_star_rating

        union all

        select
            signal_name as event,
            created_at::timestamp_tz as timestamp,
            organization_id,
            null as profile_id,
            tech_id,
            null as events_count,
            'https://admin.deel.network/organizations/' || organization_id || '/overview' as admin_link,
            object_construct(
                'Signal Id', signal_id,
                'Signal Name', signal_name,
                'List of Contract OIDs', contract_oid_list
            ) as meta_data
        from client_moving_to_own_entity

        union all

        select
            'EOR First Time Termination by Client POC' as event,
            created_at as timestamp,
            organization_id,
            profile_id,
            tech_id,
            null as events_count,
            'https://admin.deel.network/users/' || profile_id || '/profile' as admin_link,
            object_construct(
                'Date Requested', created_at::date,
                'Contract OID', contract_oid,
                'Termination Reason', request_step__reason,
                'Is Addressable', is_addressable
            ) as meta_data
        from eor_first_time_termination_by_poc

        union all

        select
            'EOR First Time Contract Creation by Client POC' as event,
            created_at as timestamp,
            organization_id,
            profile_id,
            tech_id,
            null as events_count,
            'https://admin.deel.network/users/' || profile_id || '/profile' as admin_link,
            object_construct(
                'Date Created', created_at::date,
                'Contract OID', contract_oid
            ) as meta_data
        from eor_first_time_contract_creation_by_poc

        union all

        select
            'PEO First Time Contract Creation by Client POC' as event,
            created_at as timestamp,
            organization_id,
            profile_id,
            tech_id,
            null as events_count,
            'https://admin.deel.network/users/' || profile_id || '/profile' as admin_link,
            object_construct(
                'Date Created', created_at::date,
                'Contract OID', contract_oid
            ) as meta_data
        from peo_first_time_contract_creation_by_poc

        union all

        select
            'Milestone overdue - ' || organization_id as event,
            timestamp,
            organization_id,
            null as profile_id,
            tech_id,
            null as events_count,
            'https://admin.deel.network/organizations/' || organization_id as admin_link,
            object_construct(
                'List of id of concerned entities', list_of_entities,
                'List of Milestone Overdue', list_of_milestone_overdue,
                'List of names of concerned entities', list_of_entitiy_names,
                'List of countries', list_of_countries,
                'Expected date', expected_date
            ) as meta_data
        from grouped_milestones

        union all

        select
            'Zendesk Ticket' as event,
            created_at as timestamp,
            organization_id,
            null as profile_id,
            tech_id,
            null as events_count,
            'https://admin.deel.network/organizations/' || organization_id || '/overview' as admin_link,
            object_construct(
                'Ticket ID', ticket_id,
                'Subject', subject,
                'Description', description,
                'Recipient Email', recipient_email,
                'Created at', created_at,
                'Ticket Linked Organization ID', ticket_linked_organization_id,
                'Last Updated at', last_updated_at,
                'All Comments List', all_comments_list,
                'Last Comment Created at', last_comment_created_at,
                'Inbound or Outbound', inbound_or_outbound,
                'Requester Email', requester_email,
                'Assignee Email', assignee_email
            ) as meta_data
        from zendesk_tickets

        union all

        select
            'US Tax Registrations' as event,
            registration_created_at as timestamp,
            organization_id,
            null as profile_id,
            tech_id,
            null as events_count,
            'https://admin.deel.network/organizations/' || organization_id || '/entities/' || legal_entity_id as admin_link,
            object_construct(
                'Legal Entity ID', legal_entity_id,
                'Agency Name', agency_name,
                'Field Completion Rate', cast(round(field_completion_rate * 100, 0) as int) || '%'
            ) as meta_data
        from us_tax_registrations

        union all

        select
            'Missing PEO State Registration Documents' as event,
            timestamp,
            organization_id,
            null as profile_id,
            tech_id,
            null as events_count,
            'https://admin.deel.network/organizations/' || organization_id || '/entities/' || legal_entity_id as admin_link,
            object_construct(
                'Entity Name', organization_name,
                'Status', status,
                'Document required', document_required
            ) as meta_data
        from peo_state_registration

        union all

        select
            'GSC CTA GSID completed tasks without churn reason' as event,
            process_completed_at as timestamp,
            organization_id,
            null as profile_id,
            (regexp_replace(to_time(process_completed_at), '[^0-9_]') || organization_id || row_num)::int as tech_id,
            null as events_count,
            'https://admin.deel.network/organizations/' || organization_id as admin_link,
            object_construct(
                'GSID', gsid
            ) as meta_data
        from gsc_churn_project
        where is_all_tasks_completed_without_churn_reason = true

        union all

        select
            'GSC CTA GSID completed task with churn reason' as event,
            process_completed_at as timestamp,
            organization_id,
            null as profile_id,
            (regexp_replace(to_time(process_completed_at), '[^0-9_]') || organization_id || row_num)::int as tech_id,
            null as events_count,
            'https://admin.deel.network/organizations/' || organization_id as admin_link,
            object_construct(
                'GSID', gsid
            ) as meta_data
        from gsc_churn_project
        where is_churn_reason_completed = true

        union all

        select
            'Payroll Support Cases > 10' as event,
            cycle_end_month as timestamp,
            organization_id,
            null as profile_id,
            (regexp_replace(cycle_end_month, '[^0-9_]') || organization_id)::int as tech_id,
            null as events_count,
            'https://admin.deel.network/organizations/' || organization_id as admin_link,
            object_construct(
                'Total support cases', total_inbound_payroll_support_cases,
                'Organization ID', organization_id,
                'Organization name', organization_name,
                'Cycle end month', cycle_end_month
            ) as meta_data
        from payroll_cycle

        union all

        select
            'Clients with re-run' as event,
            cycle_start_date as timestamp,
            organization_id,
            null as profile_id,
            tech_id,
            null as events_count,
            'https://admin.deel.network/organizations/' || organization_id || '/entities/' || legal_entity_id as admin_link,
            object_construct(
                'Legal Entity Name', legal_entity_name,
                'Re-run Driver', rerun_driver,
                'Cycle Change Reason', cycle_change_reason,
                'Change Reason Detail', change_reason_detail
            ) as meta_data
        from client_with_rerun

        union all

        select
            'Bad payroll cycle quality' as event,
            cycle_end_date as timestamp,
            organization_id,
            null as profile_id,
            tech_id,
            null as events_count,
            'https://admin.deel.network/organizations/' || organization_id || '/entities/' || legal_entity_id as admin_link,
            object_construct(
                'Company name', company_name,
                'Payroll submission datediff', payroll_submission_datediff,
                'Payroll versions', payroll_current_version,
                'Count of support cases', count_support_cases,
                'Ids of support cases', support_cases_ids
            ) as meta_data
        from bad_payroll_cycle_quality
    )

    select
        {{ dbt_utils.generate_surrogate_key(['event', 'tech_id']) }} as unique_key,
        event,
        timestamp,
        organization_id,
        profile_id,
        substring(tech_id, 1, 18)::int as tech_id, -- Ensuring that the tech_id does not exceed the 18-digit - limit set by Gainsight.
        admin_link,
        events_count,
        meta_data
    from final
{% endsnapshot %}
