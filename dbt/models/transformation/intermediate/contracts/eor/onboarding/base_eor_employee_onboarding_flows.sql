-- base_eor_employee_onboarding_flows.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with logs as ( -- noqa: PRS
    select
        onboarding_flow_id,
        max(case when next_id = 2 then next_status_timestamp end) as employee_clicked_activation_link_timestamp,
        -- Employee submitted details
        min(case when next_id = 29 then next_status_timestamp end) as employee_provided_additional_info_timestamp_first_attempt,
        max(case when next_id = 29 then next_status_timestamp end) as employee_provided_additional_info_timestamp_last_attempt,
        min(case when next_id = 22 then next_status_timestamp end) as employee_provided_payroll_compliance_details_timestamp_first_attempt,
        max(case when next_id = 22 then next_status_timestamp end) as employee_provided_payroll_compliance_details_timestamp_last_attempt,
        min(case when next_id = 13 then next_status_timestamp end) as employee_provided_work_eligibility_details_timestamp_first_attempt,
        max(case when next_id = 13 then next_status_timestamp end) as employee_provided_work_eligibility_details_timestamp_last_attempt,
        min(case when next_id = 18 then next_status_timestamp end) as employee_provided_compliance_docs_timestamp_first_attempt,
        max(case when next_id = 18 then next_status_timestamp end) as employee_provided_compliance_docs_timestamp_last_attempt,
        min(case when next_id = 40 then next_status_timestamp end) as employee_provided_bank_details_timestamp_first_attempt,
        max(case when next_id = 40 then next_status_timestamp end) as employee_provided_bank_details_timestamp_last_attempt,
        -- Submitted details approved by Deel
        max(case when next_id = 32 then next_status_timestamp end) as ex_approved_additonal_info_timestamp,
        max(case when previous_id = 22 and next_id = 24 then next_status_timestamp end) as ex_approved_payroll_compliance_details_timestamp,
        max(case when previous_id = 18 and next_id = 20 then next_status_timestamp end) as ex_approved_compliance_docs_timestamp,
        max(case when next_id = 16 then next_status_timestamp end) as ex_approved_work_eligibility_details_timestamp,
        -- Submitted details rejected by Deel
        max(case when previous_id = 29 and next_id = 30 then next_status_timestamp end) as ex_rejected_additonal_info_timestamp,
        max(case when previous_id = 22 and next_id = 23 then next_status_timestamp end) as ex_rejected_payroll_compliance_details_timestamp,
        max(case when previous_id = 18 and next_id = 19 then next_status_timestamp end) as ex_rejected_compliance_docs_timestamp,
        max(case when previous_id = 13 and next_id = 15 then next_status_timestamp end) as ex_rejected_work_eligibility_details_timestamp,
        -- Other timestamps
        min(case when next_id = 33 then next_status_timestamp end) as ex_sent_ea_timestamp_first_attempt,
        max(case when next_id = 33 then next_status_timestamp end) as ex_sent_ea_timestamp_last_attempt,
        max(case when (previous_id = 33 and next_id = 27) or (previous_id = 2 and next_id = 3) then next_status_timestamp end)
            as employee_signed_ea_timestamp,
        max(case when next_id = 42 then next_status_timestamp end) as deposit_marked_as_paid_timestamp,
        max(case when previous_id = 2 and next_id = 3 then next_status_timestamp end) as all_docs_approved_waiting_for_ea_countersign_timestamp,
        max(case when next_id in (5, 6) then next_status_timestamp end) as employee_onboarded_timestamp,
        max(case when previous_id = 3 and next_id in (4, 5, 6) then next_status_timestamp end) as deel_countersigned_ea_timestamp,
        max(case when previous_id = 13 and next_id = 14 then next_status_timestamp end) as work_eligibility_put_onhold_timestamp,
        max(case when next_id = 35 then next_status_timestamp end) as ea_signing_paused_timestamp,
        max(case when next_id = 7 then next_status_timestamp end) as cancelled_timestamp,

        -- Post-active timestamps
        max(case when next_id = 148 then next_status_timestamp end) as active_employee_provided_compliance_docs_timestamp_last_attempt,
        max(case when next_id = 153 then next_status_timestamp end) as active_employee_updated_employment_info_timestamp_last_attempt,
        max(case when next_id = 156 then next_status_timestamp end) as active_employee_updated_payroll_info_timestamp_last_attempt,
        max(case when next_id = 192 then next_status_timestamp end) as active_employee_provided_mising_data_timestamp_last_attempt,

        max(case when previous_id = 148 and next_id = 150 then next_status_timestamp end)
            as active_ex_approved_compliance_docs_timestamp_last_attempt,
        max(case when previous_id = 153 and next_id = 155 then next_status_timestamp end)
            as active_ex_approved_employment_info_timestamp_last_attempt,
        max(case when previous_id = 156 and next_id = 158 then next_status_timestamp end) as active_ex_approved_payroll_info_timestamp_last_attempt,
        max(case when previous_id = 192 and next_id = 194 then next_status_timestamp end) as active_ex_approved_mising_data_timestamp_last_attempt,

        count(case when next_id = 33 then 1 end) as count_ea_sent,
        count(
            case
                when
                    event_name in (
                        'EX reviewed and rejected additional details',
                        'EX reviewed and rejected Compliance Docs',
                        'EX reviewed and rejected Work Eligibility',
                        'EX reviewed and rejected Payroll and compliance details'
                    )
                    then 1
            end
        ) as number_of_total_rejections,
        count(case when event_name in ('EX reviewed and rejected additional details') then 1 end) as number_of_additional_details_rejections,
        count(case when event_name in ('EX reviewed and rejected Compliance Docs') then 1 end) as number_of_compliance_docs_rejections,
        count(case when event_name in ('EX reviewed and rejected Work Eligibility') then 1 end) as number_of_work_eligibility_rejections,
        count(case when event_name in ('EX reviewed and rejected Payroll and compliance details') then 1 end) as number_of_payroll_details_rejections,

        --Cancellation actioner
        max(case when next_id = 7 then actioner_email end) as cancellation_actioner_email

    from {{ ref('base_eor_employee_onboarding_logs') }}
    group by 1
),

last_actioner as (
    select
        onboarding_flow_id,
        actioner_email as last_actioner_email
    from {{ ref('base_eor_employee_onboarding_logs') }}
    qualify
        next_status_timestamp = max(next_status_timestamp) over (partition by onboarding_flow_id)
),

current_general_status as (
    select
        fs.eor_employee_onboarding_flow_id,
        s.name as status_name

    from {{ ref('stg_deel_public__eor_employee_flow_statuses') }} as fs
        left join {{ ref('stg_deel_public__eor_employee_onboarding_statuses') }} as s on fs.eor_employee_onboarding_status_id = s.status_id
    where s.parent_id is null
    qualify
        row_number() over (partition by fs.eor_employee_onboarding_flow_id order by status_name) = 1
),

non_invited_flows as (
    select distinct eor_employee_onboarding_flow_id
    from {{ ref('stg_deel_public__eor_employee_flow_statuses') }}
    where eor_employee_onboarding_status_id = 260
),

final as (
    select
        eof.onboarding_id,
        eof.eor_contract_id,
        case
            when eof.state_machine_instance['value'] = 'NotStarted' then 'NotStarted'
            when eof.state_machine_instance['value'] = 'Cancelled' then 'Cancelled'
            when eof.state_machine_instance['value'] = 'PostOnboarding' then 'PostOnboarding'
            when eof.state_machine_instance['value'] = 'Onboarded' then 'Onboarded'
            when eof.state_machine_instance['value'] ilike '%Active%' then 'Active'
            when eof.state_machine_instance['value']['PostOnboarding'] is not null then 'PostOnboarding'
            when eof.state_machine_instance['value']['Onboarding'] is not null then 'Onboarding'
            when eof.state_machine_instance['value']['AwaitingEACounterSign'] is not null then 'AwaitingEACounterSign'
            else 'Other'
        end as current_step,
        case
            when
                cgs.status_name = 'PostOnboarding'
                then
                    'https://admin.deel.network/dashboards/employees/'
                    || eor.employment_country
                    || '/status/'
                    || cgs.status_name
                    || '.PENSION_BENEFITS/contract/'
                    || fc.contract_oid
            else
                'https://admin.deel.network/dashboards/employees/'
                || eor.employment_country
                || '/status/'
                || cgs.status_name
                || '/contract/'
                || fc.contract_oid
        end as employee_manager_link,

        --Onboarding step
        eof.state_machine_instance['done']::boolean as is_completed,
        eof.state_machine_instance['historyValue']['states']['Onboarding']['states']['ComplianceDocs']['current']::text
            as onboarding_compliance_docs_status,
        eof.state_machine_instance['historyValue']['states']['Onboarding']['states']['PayrollComplianceDetails']['current']::text
            as onboarding_payroll_and_compliance_details_status,
        eof.state_machine_instance['historyValue']['states']['Onboarding']['states']['WorkEligibility']['current']::text
            as onboarding_work_eligibility_status,
        eof.state_machine_instance['historyValue']['states']['Onboarding']['states']['EA']['current']::text as onboarding_ea_general_status,
        eof.state_machine_instance['historyValue']['states']['Onboarding']['states']['EA']['states']['EAAdditionalDetails']['current']::text
            as onboarding_ea_additional_details_status,
        eof.state_machine_instance['historyValue']['states']['Onboarding']['states']['EA']['states']['EASigning']['current']::text
            as onboarding_ea_signing_status,

        --Awaiting Countersign step
        eof.state_machine_instance['historyValue']['states']['AwaitingEACounterSign']['current']['AffiliateCountersign']::text
            as awaiting_countersign_affiliate_status,
        eof.state_machine_instance['historyValue']['states']['AwaitingEACounterSign']['current']['BankDetails']::text
            as awaiting_countersign_bank_details_status,
        eof.state_machine_instance['historyValue']['states']['AwaitingEACounterSign']['current']['Deposit']::text
            as awaiting_countersign_deposit_status,
        eof.created_at,
        eof.updated_at,

        -- Work Eligibility data
        eof.work_eligibility_data['mobilityReviewIssue']['url']::text as work_eligibility_data_issue_url,
        eof.work_eligibility_data['mobilityReviewIssue']['key']::text as work_eligibility_data_issue_key,
        eof.work_eligibility_data['onHoldDescription']::text as work_eligibility_data_onhold_description,
        eof.work_eligibility_data['onHoldEtaResumeDate']::text as work_eligibility_data_onhold_eta_resume_date,
        eof.work_eligibility_data['onHoldReason']::text as work_eligibility_data_onhold_reason,

        -- EA signing data
        case
            when
                eof.ea_signing_data['pausedReason']::text is null
                and eof.state_machine_instance['historyValue']['states']['Onboarding']['states']['WorkEligibility']['current']::text = 'OnHold'
                then 'REDLINED - WORK ELIGIBILITY ONHOLD'
            else eof.ea_signing_data['pausedReason']::text
        end as ea_signing_paused_reason,
        case
            when onboarding_ea_signing_status = 'Paused' and current_step = 'Onboarding' then eof.ea_signing_data['estimatedResumeDate']::date
        end as ea_signing_paused_estimated_resume_date,
        coalesce(
            eof.ea_signing_data['eaAutoSend']['countryCode']::text,
            eof.ea_auto_sendout_details['details'][0]['countryCode']::text
        ) as ea_country_code,
        coalesce(
            to_timestamp(eof.ea_signing_data['eaAutoSend']['createdAt']::text),
            to_timestamp(eof.ea_auto_sendout_details['details'][0]['createdAt']::text)
        ) as ea_created_at,
        coalesce(
            eof.ea_signing_data['eaAutoSend']['name']::text,
            eof.ea_auto_sendout_details['details'][0]['name']::text
        ) as ea_contract_title,
        coalesce(
            eof.ea_signing_data['eaAutoSend']['templateId']::text,
            eof.ea_auto_sendout_details['details'][0]['id']::text
        ) as ea_template_id,
        coalesce(
            eof.ea_signing_data['eaAutoSend']['sent']::boolean,
            eof.ea_auto_sendout_details['details'][0]['sent']::boolean
        ) as is_ea_sent,
        coalesce(
            eof.ea_signing_data['eaAutoSend']['errorType']::text,
            eof.ea_auto_sendout_details['details'][0]['errorType']::text
        ) as ea_auto_send_error_type,
        coalesce(
            eof.ea_signing_data['eaAutoSend']['errorTitle']::text,
            eof.ea_auto_sendout_details['details'][0]['errorTitle']::text
        ) as ea_auto_send_error_title,
        nullif(array_to_string(
            array_cat(
                array_cat(
                    coalesce(eof.ea_signing_data['eaAutoSend']['warnings'], []),
                    coalesce(eof.ea_signing_data['eaAutoSend']['errors'], [])
                ),
                coalesce(eof.ea_auto_sendout_details['details'][0]['errors'], [])
            ),
            ','
        ), '') as ea_auto_send_errors,

        -- Post - active steps
        eof.state_machine_instance['historyValue']['current']['Active']['ComplianceDocs']::text as active_compliance_docs_status,
        eof.state_machine_instance['historyValue']['current']['Active']['EmploymentInfoUpdate']::text as active_employment_info_update_status,
        eof.state_machine_instance['historyValue']['current']['Active']['PayrollInfoUpdate']::text as active_payroll_info_update_status,
        eof.state_machine_instance['historyValue']['current']['Active']['MissingOnboardingData']::text as active_missing_onboarding_data_status,

        -- Onboarding logs - timestamps (most recent per event)

        logs.employee_clicked_activation_link_timestamp,
        logs.employee_provided_additional_info_timestamp_first_attempt,
        logs.employee_provided_additional_info_timestamp_last_attempt,
        logs.employee_provided_payroll_compliance_details_timestamp_first_attempt,
        logs.employee_provided_payroll_compliance_details_timestamp_last_attempt,
        logs.employee_provided_work_eligibility_details_timestamp_first_attempt,
        logs.employee_provided_work_eligibility_details_timestamp_last_attempt,
        logs.employee_provided_compliance_docs_timestamp_first_attempt,
        logs.employee_provided_compliance_docs_timestamp_last_attempt,
        logs.employee_provided_bank_details_timestamp_first_attempt,
        logs.employee_provided_bank_details_timestamp_last_attempt,
        logs.ex_approved_additonal_info_timestamp,
        logs.ex_approved_payroll_compliance_details_timestamp,
        logs.ex_approved_compliance_docs_timestamp,
        logs.ex_approved_work_eligibility_details_timestamp,
        logs.ex_sent_ea_timestamp_first_attempt,
        logs.ex_sent_ea_timestamp_last_attempt,
        logs.employee_signed_ea_timestamp,
        logs.deposit_marked_as_paid_timestamp,
        logs.all_docs_approved_waiting_for_ea_countersign_timestamp,
        logs.employee_onboarded_timestamp,
        logs.deel_countersigned_ea_timestamp,
        coalesce(logs.count_ea_sent, 0) as number_of_employee_agreements_sent,
        coalesce(logs.number_of_total_rejections, 0) as number_of_total_rejections,
        coalesce(logs.number_of_additional_details_rejections, 0) as number_of_additional_details_rejections,
        coalesce(logs.number_of_compliance_docs_rejections, 0) as number_of_compliance_docs_rejections,
        coalesce(logs.number_of_work_eligibility_rejections, 0) as number_of_work_eligibility_rejections,
        coalesce(logs.number_of_payroll_details_rejections, 0) as number_of_payroll_details_rejections,
        logs.work_eligibility_put_onhold_timestamp,
        logs.ea_signing_paused_timestamp,
        iff(current_step = 'Cancelled', coalesce(logs.cancelled_timestamp, eof.updated_at), null) as cancelled_timestamp,
        logs.ex_rejected_additonal_info_timestamp,
        logs.ex_rejected_payroll_compliance_details_timestamp,
        logs.ex_rejected_compliance_docs_timestamp,
        logs.ex_rejected_work_eligibility_details_timestamp,
        logs.active_employee_provided_compliance_docs_timestamp_last_attempt,
        logs.active_employee_updated_employment_info_timestamp_last_attempt,
        logs.active_employee_updated_payroll_info_timestamp_last_attempt,
        logs.active_employee_provided_mising_data_timestamp_last_attempt,
        logs.active_ex_approved_compliance_docs_timestamp_last_attempt,
        logs.active_ex_approved_employment_info_timestamp_last_attempt,
        logs.active_ex_approved_payroll_info_timestamp_last_attempt,
        logs.active_ex_approved_mising_data_timestamp_last_attempt,
        logs.cancellation_actioner_email,
        case
            when logs.cancellation_actioner_email is null then null
            when logs.cancellation_actioner_email ilike '%deel.com%' then 'internal_deel'
            else 'external_client'
        end as cancellation_actioner_type,
        iff(logs.count_ea_sent > 1, true, false) as has_more_than_one_employee_agreement_sent,
        iff(current_step != 'NotStarted', 1, 0)
        + iff(onboarding_ea_additional_details_status in ('EAAdditionalDetailsApproved'), 1, 0)
        + iff(onboarding_payroll_and_compliance_details_status in ('PayrollComplianceDetailsApproved'), 1, 0)
        + iff(onboarding_compliance_docs_status in ('ComplianceDocsApproved'), 1, 0)
        + iff(onboarding_ea_signing_status in ('EASigned'), 1, 0) || '/5' as onboarding_checklist_items_done,
        efc.invited_contractor_email as invited_employee_email,
        iff(onboarding_ea_signing_status = 'EASigned', true, false) as is_ea_signed_by_employee,
        case
            when la.last_actioner_email ilike any ('%@deel.com', '%@letsdeel.com') then la.last_actioner_email
            when la.last_actioner_email is null then null
            else 'client'
        end as last_actioner_email,
        iff(onboarding_ea_additional_details_status in ('AwaitingReview', 'EAAdditionalDetailsApproved'), true, false)
            as has_additional_info_provided,
        iff(onboarding_compliance_docs_status in ('AwaitingReview', 'ComplianceDocsApproved'), true, false) as has_compliance_docs_provided,
        iff(onboarding_payroll_and_compliance_details_status in ('AwaitingReview', 'PayrollComplianceDetailsApproved'), true, false)
            as has_payroll_and_compliance_details_provided,
        iff(onboarding_work_eligibility_status in ('AwaitingReview', 'WorkEligibilityApproved'), true, false) as has_work_eligibility_provided,
        datediff('hour', eof.created_at, logs.deel_countersigned_ea_timestamp) / 24 as onboarding_duration_days,
        {{ datediff_hours_excluding_weekends('eof.created_at', 'logs.deel_countersigned_ea_timestamp') }} / 24 as onboarding_duration_business_days,
        iff(
            logs.deel_countersigned_ea_timestamp is not null
            and onboarding_ea_signing_status = 'EASigned'
            and current_step not in ('AwaitingEACounterSign', 'Cancelled', 'Onboarding'),
            true,
            false
        ) as is_ea_countersigned,
        -- How much time onboarding waits on current status?

        -- Actionable by Deel
        -- ONBOARDING TASKS
        -- HRX to review additional info
        iff(
            onboarding_ea_additional_details_status = 'AwaitingReview' and current_step = 'Onboarding',
            datediff(minute, logs.employee_provided_additional_info_timestamp_last_attempt, current_timestamp()) / 60,
            null
        ) as duration_hours_since_employee_provided_additional_info_last_attempt,
        iff(
            onboarding_ea_additional_details_status = 'AwaitingReview' and current_step = 'Onboarding',
            {{ datediff_hours_excluding_weekends('logs.employee_provided_additional_info_timestamp_last_attempt', current_timestamp()) }},
            null
        )
            as duration_business_hours_since_employee_provided_additional_info_last_attempt,
        -- HRX to review work eligibility

        iff(
            onboarding_compliance_docs_status = 'AwaitingReview' and current_step = 'Onboarding',
            datediff(minute, logs.employee_provided_compliance_docs_timestamp_last_attempt, current_timestamp()) / 60,
            null
        ) as duration_hours_since_employee_provided_compliance_docs_last_attempt,
        iff(
            onboarding_compliance_docs_status = 'AwaitingReview' and current_step = 'Onboarding',
            {{ datediff_hours_excluding_weekends('logs.employee_provided_compliance_docs_timestamp_last_attempt', current_timestamp()) }},
            null
        )
            as duration_business_hours_since_employee_provided_compliance_docs_last_attempt,
        -- HRX to review compliance documents

        iff(
            onboarding_payroll_and_compliance_details_status = 'AwaitingReview' and current_step = 'Onboarding',
            datediff(minute, logs.employee_provided_payroll_compliance_details_timestamp_last_attempt, current_timestamp()) / 60,
            null
        ) as duration_hours_since_employee_provided_payroll_compliance_details_last_attempt,
        iff(
            onboarding_payroll_and_compliance_details_status = 'AwaitingReview' and current_step = 'Onboarding',
            {{ datediff_hours_excluding_weekends('logs.employee_provided_payroll_compliance_details_timestamp_last_attempt', current_timestamp()) }},
            null
        )
            as duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt,
        -- HRX to review payroll & compliance details

        iff(
            onboarding_work_eligibility_status = 'AwaitingReview' and current_step = 'Onboarding',
            datediff(minute, logs.employee_provided_work_eligibility_details_timestamp_last_attempt, current_timestamp()) / 60,
            null
        ) as duration_hours_since_employee_provided_work_eligibility_details_last_attempt,
        iff(
            onboarding_work_eligibility_status = 'AwaitingReview' and current_step = 'Onboarding',
            {{ datediff_hours_excluding_weekends('logs.employee_provided_work_eligibility_details_timestamp_last_attempt', current_timestamp()) }},
            null
        )
            as duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt,
        -- HRX to send employee agreement

        iff(
            onboarding_ea_general_status = '{"EASigning":"AwaitingToSendEA"}' and current_step = 'Onboarding',
            datediff(minute, eof.updated_at, current_timestamp()) / 60,
            null
        ) as duration_hours_since_awaiting_to_send_employee_agreement_last_attempt,
        iff(
            onboarding_ea_general_status = '{"EASigning":"AwaitingToSendEA"}' and current_step = 'Onboarding',
            {{ datediff_hours_excluding_weekends('eof.updated_at', current_timestamp()) }},
            null
        )
            as duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt,

        -- Oldest onboarding task actionable by HRX
        greatest(
            coalesce(duration_business_hours_since_employee_provided_additional_info_last_attempt, 0),
            coalesce(duration_business_hours_since_employee_provided_compliance_docs_last_attempt, 0),
            coalesce(duration_business_hours_since_employee_provided_payroll_compliance_details_last_attempt, 0),
            coalesce(duration_business_hours_since_employee_provided_work_eligibility_details_last_attempt, 0),
            coalesce(duration_business_hours_since_awaiting_to_send_employee_agreement_last_attempt, 0)
        ) as duration_business_hours_since_oldest_event_actionable_by_deel,

        -- POST - ACTIVE TASKS
        -- Active contract - HRX to review compliance_docs
        iff(
            active_compliance_docs_status = 'AwaitingReview' and current_step = 'Active',
            datediff(minute, logs.active_employee_provided_compliance_docs_timestamp_last_attempt, current_timestamp()) / 60,
            null
        ) as active_duration_hours_since_employee_provided_compliance_docs_last_attempt,
        iff(
            active_compliance_docs_status = 'AwaitingReview' and current_step = 'Active',
            {{ datediff_hours_excluding_weekends('logs.active_employee_provided_compliance_docs_timestamp_last_attempt', current_timestamp()) }},
            null
        )
            as active_duration_business_hours_since_employee_provided_compliance_docs_last_attempt,

        -- Active contract - HRX to review compliance_docs
        iff(
            active_employment_info_update_status = 'AwaitingReview' and current_step = 'Active',
            datediff(minute, logs.active_employee_updated_employment_info_timestamp_last_attempt, current_timestamp()) / 60,
            null
        ) as active_duration_hours_since_employee_updated_employment_info_last_attempt,
        iff(
            active_employment_info_update_status = 'AwaitingReview' and current_step = 'Active',
            {{ datediff_hours_excluding_weekends('logs.active_employee_updated_employment_info_timestamp_last_attempt', current_timestamp()) }},
            null
        )
            as active_duration_business_hours_since_employee_updated_employment_info_last_attempt,

        -- Active contract - HRX to review compliance_docs
        iff(
            active_payroll_info_update_status = 'AwaitingReview' and current_step = 'Active',
            datediff(minute, logs.active_employee_updated_payroll_info_timestamp_last_attempt, current_timestamp()) / 60,
            null
        ) as active_duration_hours_since_employee_updated_payroll_info_last_attempt,
        iff(
            active_payroll_info_update_status = 'AwaitingReview' and current_step = 'Active',
            {{ datediff_hours_excluding_weekends('logs.active_employee_updated_payroll_info_timestamp_last_attempt', current_timestamp()) }},
            null
        )
            as active_duration_business_hours_since_employee_updated_payroll_info_last_attempt,

        -- Active contract - HRX to review compliance_docs
        iff(
            active_missing_onboarding_data_status = 'AwaitingReview' and current_step = 'Active',
            datediff(minute, logs.active_employee_provided_mising_data_timestamp_last_attempt, current_timestamp()) / 60,
            null
        ) as active_duration_hours_since_employee_provided_mising_data_last_attempt,
        iff(
            active_missing_onboarding_data_status = 'AwaitingReview' and current_step = 'Active',
            {{ datediff_hours_excluding_weekends('logs.active_employee_provided_mising_data_timestamp_last_attempt', current_timestamp()) }},
            null
        )
            as active_duration_business_hours_since_employee_provided_mising_data_last_attempt,

        -- Oldest active task actionable by HRX
        greatest(
            coalesce(active_duration_hours_since_employee_provided_compliance_docs_last_attempt, 0),
            coalesce(active_duration_hours_since_employee_updated_employment_info_last_attempt, 0),
            coalesce(active_duration_hours_since_employee_updated_payroll_info_last_attempt, 0),
            coalesce(active_duration_hours_since_employee_provided_mising_data_last_attempt, 0)
        ) as active_duration_hours_since_oldest_event_actionable_by_deel,
        greatest(
            coalesce(active_duration_business_hours_since_employee_provided_compliance_docs_last_attempt, 0),
            coalesce(active_duration_business_hours_since_employee_updated_employment_info_last_attempt, 0),
            coalesce(active_duration_business_hours_since_employee_updated_payroll_info_last_attempt, 0),
            coalesce(active_duration_business_hours_since_employee_provided_mising_data_last_attempt, 0)
        ) as active_duration_business_hours_since_oldest_event_actionable_by_deel,


        --Actionable by employee
        iff(current_step = 'NotStarted', datediff(minute, eof.created_at, current_timestamp()) / 60, null) as duration_hours_since_welcome_email_sent,
        iff(
            onboarding_ea_signing_status = 'AwaitingEmployeeSignature' and current_step = 'Onboarding',
            datediff(minute, logs.ex_sent_ea_timestamp_last_attempt, current_timestamp()) / 60,
            null
        ) as duration_hours_since_ex_sent_ea_last_attempt,
        iff(
            onboarding_ea_additional_details_status = 'AwaitingEmployeeSubmit' and current_step = 'Onboarding',
            datediff(minute, logs.employee_clicked_activation_link_timestamp, current_timestamp()) / 60,
            null
        ) as duration_hours_since_awaiting_additional_info_submit,
        iff(
            onboarding_compliance_docs_status = 'AwaitingEmployeeSubmit' and current_step = 'Onboarding',
            datediff(minute, logs.employee_clicked_activation_link_timestamp, current_timestamp()) / 60,
            null
        ) as duration_hours_since_awaiting_compliance_docs_submit,
        iff(
            onboarding_payroll_and_compliance_details_status = 'AwaitingEmployeeSubmit' and current_step = 'Onboarding',
            datediff(minute, logs.employee_clicked_activation_link_timestamp, current_timestamp()) / 60,
            null
        ) as duration_hours_since_awaiting_payroll_and_compliance_details_submit,
        iff(
            onboarding_work_eligibility_status = 'AwaitingEmployeeSubmit' and current_step = 'Onboarding',
            datediff(minute, logs.employee_clicked_activation_link_timestamp, current_timestamp()) / 60,
            null
        ) as duration_hours_since_awaiting_work_eligibility_submit,
        iff(
            onboarding_ea_additional_details_status = 'EAAdditionalDetailsRejected' and current_step = 'Onboarding',
            datediff(minute, logs.ex_rejected_additonal_info_timestamp, current_timestamp()) / 60,
            null
        ) as duration_hours_since_additional_info_rejected,
        iff(
            onboarding_compliance_docs_status = 'ComplianceDocsRejected' and current_step = 'Onboarding',
            datediff(minute, logs.ex_rejected_compliance_docs_timestamp, current_timestamp()) / 60,
            null
        ) as duration_hours_since_compliance_docs_rejected,
        iff(
            onboarding_payroll_and_compliance_details_status = 'PayrollComplianceDetailsRejected' and current_step = 'Onboarding',
            datediff(minute, logs.ex_rejected_payroll_compliance_details_timestamp, current_timestamp()) / 60,
            null
        ) as duration_hours_since_payroll_and_compliance_details_rejected,
        iff(
            onboarding_work_eligibility_status = 'WorkEligibilityRejected' and current_step = 'Onboarding',
            datediff(minute, logs.ex_rejected_work_eligibility_details_timestamp, current_timestamp()) / 60,
            null
        ) as duration_hours_since_work_eligibility_rejected,

        --Onhold or paused
        iff(
            onboarding_work_eligibility_status = 'OnHold' and current_step = 'Onboarding',
            datediff(minute, logs.work_eligibility_put_onhold_timestamp, current_timestamp()) / 60,
            null
        ) as duration_hours_since_work_eligibility_put_onhold,
        iff(
            onboarding_ea_signing_status = 'Paused' and current_step = 'Onboarding',
            datediff(minute, logs.ea_signing_paused_timestamp, current_timestamp()) / 60,
            null
        ) as duration_hours_since_ea_signing_paused,

        -- Dimensions for HRX Daily Tasks dashboard
        iff(current_step = 'Onboarding', datediff(minute, eof.updated_at, current_timestamp()) / 60, null)
            as duration_hours_since_last_onboarding_update,
        iff(current_step = 'Onboarding', {{ datediff_hours_excluding_weekends('eof.updated_at', current_timestamp()) }}, null)
            as duration_business_hours_since_last_onboarding_update,
        case
            when
                iff(duration_hours_since_work_eligibility_put_onhold is not null, duration_hours_since_work_eligibility_put_onhold, 0) / 24 > 30
                then true
            when iff(duration_hours_since_ea_signing_paused is not null, duration_hours_since_ea_signing_paused, 0) / 24 > 30 then true
            when
                iff(
                    duration_hours_since_ea_signing_paused is null
                    and duration_hours_since_work_eligibility_put_onhold is null
                    and current_step = 'Onboarding',
                    duration_hours_since_last_onboarding_update,
                    0
                )
                / 24
                > 20
                then true
            else false
        end as is_aged_or_expired,
        case
            when
                iff(duration_hours_since_work_eligibility_put_onhold is not null, duration_hours_since_work_eligibility_put_onhold, 0) / 24 > 30
                then 'OnHold for over 30 days'
            when
                iff(duration_hours_since_ea_signing_paused is not null, duration_hours_since_ea_signing_paused, 0) / 24 > 30
                then 'Paused for over 30 days'
            when
                iff(
                    duration_hours_since_ea_signing_paused is null
                    and duration_hours_since_work_eligibility_put_onhold is null
                    and current_step = 'Onboarding',
                    duration_hours_since_last_onboarding_update,
                    0
                )
                / 24
                > 20
                then 'No activity for over 20 days'
        end as aged_or_expired_category,
        iff(
            current_step = 'Onboarding'
            and (
                onboarding_ea_additional_details_status = 'AwaitingReview'
                or onboarding_compliance_docs_status = 'AwaitingReview'
                or onboarding_payroll_and_compliance_details_status = 'AwaitingReview'
                or onboarding_work_eligibility_status = 'AwaitingReview'
                or onboarding_ea_general_status = '{"EASigning":"AwaitingToSendEA"}'
            ), true, false
        ) as is_actionable_by_deel,

        -- Post - active tasks
        iff(
            current_step = 'Active'
            and (
                active_compliance_docs_status = 'AwaitingReview'
                or active_employment_info_update_status = 'AwaitingReview'
                or active_payroll_info_update_status = 'AwaitingReview'
                or active_missing_onboarding_data_status = 'AwaitingReview'
            ), true, false
        ) as is_active_actionable_by_deel,

        nif.eor_employee_onboarding_flow_id is not null as is_not_invited

    from
        {{ ref('stg_deel_public__eor_employee_onboarding_flows') }} as eof
        left join logs
            on eof.onboarding_id = logs.onboarding_flow_id
        left join current_general_status as cgs
            on eof.onboarding_id = cgs.eor_employee_onboarding_flow_id
        left join last_actioner as la
            on eof.onboarding_id = la.onboarding_flow_id
        left join {{ ref('int_eor_contracts') }} as eor
            on eof.eor_contract_id = eor.eor_contract_id
        left join {{ ref('stg_deel_public__contract') }} as fc
            on eor.contract_id = fc.contract_id
        left join {{ ref('stg_deel_public__contract') }} as efc
            on eor.eor_employee_contract_id = efc.contract_id
        left join non_invited_flows as nif
            on eof.onboarding_id = nif.eor_employee_onboarding_flow_id
    where
        eof.xstate_template_id != 404
)

select *
from final
