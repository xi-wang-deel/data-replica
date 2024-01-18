--int_zendesk_support_deel__root_cause_mapping.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with labels_mapping as (
    select
        t.ticket_id,
        t.created_at,
        t.custom_domain,
        tfo1.name as domain_label,
        t.custom_product_team,
        tfo2.name as product_team_label
    from
        {{ ref('stg_zendesk_support_deel__tickets') }} as t
        left join {{ ref('stg_zendesk_support_deel__tickets_field_option') }} as tfo1
            on t.custom_domain = tfo1.value
        left join {{ ref('stg_zendesk_support_deel__tickets_field_option') }} as tfo2
            on t.custom_product_team = tfo2.value
    where t.custom_domain is not null
)

select
    ticket_his.ticket_id,
    ticket_his.value as last_chat_load_root_cause,
    case
        when ticket_his.value in (
            'product_general__partnership_offerrings__partnership_offering',
            'product_general__demo_call__scheduling_a_demo_call_-_emea',
            'product_general__demo_call__scheduling_a_demo_call_-_nam_/_latam',
            'product_general__demo_call__scheduling_a_demo_call_-_apac',
            'product_general__referrals_functionality__general_information_or_question',
            'product_general__referrals_functionality__feedback/request',
            'product_general__referrals_functionality__other'
        ) then 'Growth'
        when ticket_his.value in (
            'account__contractor_setup__changing_personal_details',
            'account__contractor_setup__signup_before_invite',
            'account__general__email_verification',
            'account__onboarding__onboarding_tracker_issues',
            'contractor_contracts__setup__signing_a_contract_email_mismatch',
            'onboarding__mass_onboarding__flow',
            'other__soc2_and_soc3_request',
            'account__contractor_setup__account_verification',
            'account__contractor_setup__general_information_or_questions',
            'account__log_in__2fa_reset',
            'account__contractor_setup__changing_personal_details',
            'account__log_in__other',
            'account__log_in__password_reset_issues',
            'account__general__email_verification',
            'account__log_in__system_downtime',
            'account__general__email_change',
            'other__soc2_and_soc3_request',
            'account__general__possible_account_take_over'
        ) then 'Onboarding'
        when ticket_his.value in (
            'verifications__background_check__certn_application_flow',
            'verifications__background_check__request',
            'verifications__client_edd_verification',
            'verifications__i9',
            'verifications__kyc__details_on_existing_manual_verification_request',
            'verifications__kyc__expired_docs',
            'verifications__kyc__rejection_reason',
            'verifications__kyc__technical_issues',
            'account__client_setup__edd_verification',
            'account__verifications__client_edd_verification',
            'account__verifications__contractor_verification__failed_veriff_verification',
            'account__verifications__contractor_verification__general_verification_related_questions',
            'account__verifications__contractor_verification__unable_to_submit_manual_verification',
            'compliance__edd_2',
            'compliance__kyc_approval',
            'compliance__edd_1',
            'compliance__client_verification___edd2'
        ) then 'Verification'
        when ticket_his.value in (
            'account__contractor_setup__compliance_documents__assistance_to_fill_out_document',
            'account__contractor_setup__compliance_documents__platform_assistance_or_tech_issues',
            'account__contractor_setup__compliance_documents__requirement_necessity_or_unable_to_provide',
            'account__contractor_setup__compliance_documents'
        ) then 'Documents'
        when ticket_his.value in (
            'product_general__taxes__general_information',
            'account__general__delete_account',
            'product_general__taxes__1099_inquiry_/_submission',
            'product_general__taxes__other',
            'account__other__other',
            'account__client_setup__setting_up_teams',
            'account__contractor_setup__changing_account_type',
            'account__client_setup__setting_permissions_for_team_members',
            'account__client_setup__changing_personal/company_details',
            'product_general__notifications__other',
            'product_general__notifications__general_info/changes_to_notification_settings',
            'product_general__taxes__feedback/request',
            'product_general__taxes__form_type_change',
            'product_general__taxes__incorrect_amount_on_display',
            'product_general__notifications__feedback/request',
            'product_general__notifications__remove_from_mailing_list',
            'contractor_contracts___background_check_request',
            'contractor_contracts__setup__filling_the_tax_forms'
        ) then 'Platform'
        when ticket_his.value in (
            'contractor_contracts__managing__equipment_agreements',
            'contractor_contracts__managing__stock_options',
            'eor__employee__stock_options',
            'contractor_contracts__managing__dpa_agreements',
            'contractor_contracts__managing__upgrade_to_deel_premium',
            'contractor_contracts__setup__deel_premium_-_general_questions_and_information',
            'product_general__perks__code_not_working',
            'product_general__perks__general_question_on_an_active_perk',
            'product_general__perks__other',
            'integrations__hofy__equipment_questions',
            'integrations__hofy__requesting_equipment',
            'integrations__hofy__returning_equipment',
            'integrations__hofy__invoices',
            'integrations__hofy__hofy_support',
            'integrations__wework__wework_questions'
        ) then 'Extra'
        when ticket_his.value in (
            'contractor_contracts__managing__contract_list_buttons_and_ui',
            'product_general__reports__general_information',
            'product_general__reports__issue_with_an_exisitng_report',
            'product_general__reports__other',
            'product_general__reports__feedback/request'
        ) then 'HRIS'
        when ticket_his.value in (
            'global_payroll__legal',
            'global_payroll__payroll___payments',
            'global_payroll__employee_onboarding',
            'global_payroll__documentation_collection',
            'global_payroll__country_specific',
            'global_payroll__general_inquiry',
            'global_payroll__reports___adjustments'
        ) then 'Payroll'
        when ticket_his.value in (
            'payments__client_payments__setting_up_a_payment_method',
            'payments__deel_advance__other',
            'payments__early_withdrawal__feedback/request',
            'payments__early_withdrawal__fees_mismatch',
            'payments__client_payments__feedback/request',
            'payments__deel_advance__request_status_/_rejection_reason',
            'payments__deel_advance__feedback/request',
            'payments__contractor_withdrawals__estimate_for_payment_to_be_on_balance__client_paid_late',
            'payments__client_payments__auto-payment_issues',
            'payments__deel_advance__general_information',
            'payments__client_payments__overdue_payments_issues',
            'payments__deel_advance__repayment_issues',
            'payments__client_payments__payment_amount_inquiry',
            'payments__client_payments__general_information_of_payments_on_deel',
            'payments__early_withdrawal__general_information',
            'payments__early_withdrawal__eligibility_issues',
            'payments__client_payments__refunds',
            'payments__client_payments__other',
            'payments__client_payments__failed_payment_/_payment_issue',
            'payments__client_payments__receipt_issues/questions',
            'payments__early_withdrawal__other'
        ) then 'Pay-in'
        when ticket_his.value in (
            'payments__contractor_withdrawals__setting_up_a_withdrawal_-_payoneer',
            'payments__deel_card__card_delivery',
            'payments__deel_card__card_verification_issues',
            'payments__deel_card__transactions_issues',
            'payments__contractor_withdrawals__withdrawal_issue_-_dlocal',
            'payments__contractor_withdrawals__withdrawal_issue_-_wise',
            'payments__contractor_withdrawals__withdrawal_issue_-_jpm',
            'payments__contractor_withdrawals__withdrawal_issue_-_payoneer',
            'payments__contractor_withdrawals__withdrawal_eta_-_paypal',
            'payments__contractor_withdrawals__withdrawal_eta_-_payoneer',
            'payments__contractor_withdrawals__setting_up_a_withdrawal_-_general_info',
            'payments__contractor_withdrawals__fees_or_rates_questions/issues',
            'payments__contractor_withdrawals__setting_up_a_withdrawal_-_wise',
            'payments__contractor_withdrawals__withdrawal_eta_-_coinbase',
            'payments__contractor_withdrawals__withdrawal_eta_-_revolut',
            'payments__contractor_withdrawals__feedback/request',
            'payments__contractor_withdrawals__withdrawal_issue_-_general_info',
            'payments__contractor_withdrawals__mt103_request',
            'payments__deel_card__cancel_card',
            'payments__deel_card__other',
            'payments__deel_card__general_information',
            'payments__contractor_withdrawals__withdrawal_eta_-_wise',
            'payments__contractor_withdrawals__estimate_for_payment_to_be_on_balance__before_payday',
            'payments__contractor_withdrawals__setting_up_a_withdrawal_-_coinbase',
            'payments__deel_card__feedback/request',
            'payments__deel_card__refund_did_not_arrive_to_wallet',
            'payments__contractor_withdrawals__other',
            'payments__contractor_withdrawals__setting_up_a_withdrawal_-_paypal',
            'payments__contractor_withdrawals__swift_changes__inquiry',
            'payments__contractor_withdrawals__withdrawal_issue_-_revolut',
            'payments__contractor_withdrawals__setting_up_a_withdrawal_-_revolut',
            'payments__contractor_withdrawals__withdrawal_eta_-_dlocal',
            'payments__contractor_withdrawals__withdrawal_issue_-_coinbase',
            'payments__contractor_withdrawals__setting_up_a_withdrawal_-_bank_transfer',
            'payments__contractor_withdrawals__withdrawal_cancellation',
            'payments__deel_card__funds_missing_from_wallet',
            'payments__contractor_withdrawals__withdrawal_issue_-_paypal',
            'payments__contractor_withdrawals__withdrawal_eta_-_general_info',
            'payments__contractor_withdrawals__withdrawal_eta_-_jpm'
        ) then 'Pay-out'
        when ticket_his.value in (
            'payments__other__other',
            'payments__contractor_withdrawals__estimate_for_payment_to_be_on_balance'
        ) then 'Payments'
        when ticket_his.value in (
            'eor__employee_mobility__product_support',
            'eor__employee_visa__visa_availability',
            'eor__employee_visa__visa_fees_quoting_and_invoicing',
            'eor__employee_visa__visa_sponsorship_request_status',
            'eor__employee_visa__visa_support__business_travel',
            'eor__employee_visa__visa_support__nomad_or_standalone_visa_questions',
            'eor__employee_visa__visa_support__personal_travel_or_vacation',
            'eor__employee_visa__visa_support__supporting_documents',
            'eor__employee_visa__visa_support__visa_assessment_questions',
            'eor__employee_visa__visa_support__work_eligibility_assessment_requests',
            'eor__employee_visa__visa_termination',
            'eor__visa_support_outbound',
            'eor__client__visa_availibility_or_inquiry',
            'eor__employee_visa__requesting_visa_sponsorship',
            'eor__employee_visa__uploading_visa_or_proof_of_work_documents',
            'eor__employee_visa__visa_for_business_travel',
            'eor__employee_visa__visa_invoicing',
            'eor__employee_visa__visa_sponsorship_request_status',
            'eor__employee_visa__visa_termination',
            'eor__setup_stage__employee__compliance_documents__visa_or_proof_of_work_documents',
            'eor__setup_stage__employee_visa__visa_for_business_travel',
            'eor__setup_stage__employee_visa__visa_invoicing',
            'eor__setup_stage__employee_visa__visa_termination',
            'eor__setup_stage__employee_visa__requirements_for_vacation',
            'eor__before_the_setup__general_country_information__employee_visa_requirements'
        ) then 'Mobility'
        when ticket_his.value = 'customer_success__termination_status' then 'Contracts Core'
        when ticket_his.value ilike 'integrations%' then 'Integrations'
        when ticket_his.value ilike 'contract%' then 'Contracts Core'
        when ticket_his.value ilike 'eor%' then 'EOR'
        when ticket_his.value in (
            'account__general__other',
            'product_general__other__other',
            'product_general__general_info__job/career_options',
            'product_general__general_info__country_availibility',
            'product_general__general_info__service_fees_inquiry',
            'account__general__feedback/request',
            'product_general__insurance__general_information_or_questions',
            'product_general__insurance__other',
            'product_general__insurance__not_able_to_request_a_quote',
            'other__random/spam__random/spam',
            'other__duplicate_conversation__duplicate_conversation',
            'product_general__general_info__general'
        ) then 'Other'
        else 'Other'
    end as root_cause_team,
    ticket_his.updated as last_root_cause_date,

    -- https://docs.google.com/spreadsheets/d/1JAfYSdddMZu74Ao0Hoj4MmukZ2yV3e8WWYofvDoA0XQ/edit?pli=1#gid=1498861187
    -- File has 643 rows & updates https://docs.google.com/spreadsheets/d/1w3ifV1h9FiTA1wESSQ0TIoIUPBM2BYA9nn7G7ki58o0/edit#gid=41738862
    -------------------
    iff(
        ticket.custom_domain is null and ticket.created_at::date < '2023-10-06',
        case
            when
                ticket_his.value in (
                    'integrations__api',
                    'api__issues_general',
                    'deel_api__requests_api_deel',
                    'deel_api__requests_api_partners',
                    'deel_api__scim_okta_provisioning',
                    'api_and_integrations__deel_api__requests_api_deel',
                    'api_and_integrations__deel_api__requests_api_partners'
                )
                --and ticket.custom_domain is null
                then 'API' -- #2 cases in Root Cause Revamp List
            when
                ticket_his.value in (
                    'contractor_contracts__managing__amendments',
                    'contractor_contracts__managing__commission_agents',
                    'contractor_contracts__managing__cycle_synchronization',
                    'contractor_contracts__managing__feedback/request',
                    'contractor_contracts__managing__invoice_adjustment',
                    'contractor_contracts__managing__one-off_payments',
                    'contractor_contracts__managing__other',
                    'contractor_contracts__managing__terminating_/_reinstating_contracts',
                    'contractor_contracts__managing__time_off_submission',
                    'contractor_contracts__managing__work_submission',
                    'contractor_contracts__setup__feedback/request',
                    'contractor_contracts__setup__general_information',
                    'contractor_contracts__setup__other',
                    'contractor_contracts__setup__signning_a_contract',
                    'contractor_contracts__setup__signing_a_contract',
                    'contractor_contracts__setup__which_type_questioning',
                    'contractor_contracts__reports',
                    'contractor_contracts__managing__invoice_adjustment_approval',
                    'contractor_contracts__managing__invoice_adjustment_add/delete/edit',
                    'contractor_contracts__managing__invoice_adjustment_VAT',
                    'contractor_contracts__managing__invoice_adjustment_mass',
                    'contractor_contracts__managing__amendments_contractor_initiated',
                    'contractor_contracts__managing__amendments_field_payments',
                    'contractor_contracts__managing__amendments_mass',
                    'contractor_contracts__setup__signing_a_contract_general_questions',
                    'contractor_contracts__setup__signing_a_contract_forex',
                    'contractor_contracts__setup__signing_a_contract_email_mismatch',
                    'contractor_contracts__managing__work_submission_submit/edit/delete',
                    'contractor_contracts__managing__work_submission_approval',
                    'contractor_contracts__managing__work_submission_cutoff',
                    'contractor_contracts__managing__amendments__contractor_initiated',
                    'contractor_contracts__managing__amendments__field_payments',
                    'contractor_contracts__managing__amendments__mass_amendments',
                    'contractor_contracts__managing__extras_and_other__commission_agents',
                    'contractor_contracts__managing__extras_and_other__feedback/request',
                    'contractor_contracts__managing__extras_and_other__time_off_submission',
                    'contractor_contracts__managing__invoices__invoice_adjustment__add/delete/edit_items',
                    'contractor_contracts__managing__invoices__invoice_adjustment__approval',
                    'contractor_contracts__managing__invoices__invoice_adjustment__mass_adjustments',
                    'contractor_contracts__managing__invoices__invoice_adjustment__VAT',
                    'contractor_contracts__managing__invoices__one-off_payments',
                    'contractor_contracts__managing__payment_due_date_not_clear',
                    'contractor_contracts__managing__work_submission__approval',
                    'contractor_contracts__managing__work_submission__cutoff',
                    'contractor_contracts__managing__work_submission__submit/edit/delete_work_submission',
                    'contractor_contracts__setup__signing_a_contract'
                )
                --and ticket.custom_domain is null
                then 'Contracts - Core' -- #15 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'contractor_contracts__invoice___receipts__add_information_on_invoice',
                    'contractor_contracts__invoice___receipts__cancelling/reinstating_invoices',
                    'contractor_contracts__invoice___receipts__custom_invoice_upload',
                    'contractor_contracts__invoice___receipts__feedback/request',
                    'contractor_contracts__invoice___receipts__mismatch_information_on_invoice',
                    'contractor_contracts__invoice___receipts__other',
                    'contractor_contracts__invoice___receipts__payment_approvals',
                    'contractor_contracts__managing__invoices__invoice_actions__add_information_on_invoice',
                    'contractor_contracts__managing__invoices__invoice_actions__cancelling/reinstating_invoices',
                    'contractor_contracts__managing__invoices__invoice_actions__cancelling/reinstating_invoices',
                    'contractor_contracts__managing__invoices__invoice_actions__custom_invoice_upload',
                    'contractor_contracts__managing__invoices__invoice_actions__payment_approvals',
                    'contractor_contracts__managing__invoices__mismatch_information_on_invoice'
                )
                --and ticket.custom_domain is null
                then 'Contracts Invoices' --#7 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'contractor_contracts___deel_shield',
                    'contractor_contracts__managing__upgrade_to_deel_premium',
                    'contractor_contracts__setup__deel_premium_-_general_questions_and_information',
                    'deel_shield__client__amendment_questions',
                    'deel_shield__client__onboarding',
                    'deel_shield__client__sign-up_question',
                    'deel_shield__client__terminations',
                    'product_general__deel_shield__client',
                    'product_general__deel_shield__client__amendment_questions',
                    'product_general__deel_shield__client__onboarding',
                    'product_general__deel_shield__client__payment_issues/questions',
                    'product_general__deel_shield__client__sign-up_question',
                    'product_general__deel_shield__client__terminations',
                    'product_general__deel_shield__client__upgrade_requests',
                    'product_general__deel_shield__employee__contract_questions',
                    'product_general__deel_shield__employee__onboarding',
                    'deel_shield__amendment_questions',
                    'deel_shield__onboarding',
                    'deel_shield__sign-up_question',
                    'deel_shield__terminations'
                )
                --and ticket.custom_domain is null
                then 'Contracts - Shield' --#16 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'payments__deel_advance__cancellation_request',
                    'payments__deel_advance__eligibility_issues/questions',
                    'payments__deel_advance__feedback/request',
                    'payments__deel_advance__fees_or_fx',
                    'payments__deel_advance__general_information',
                    'payments__deel_advance__limits',
                    'payments__deel_advance__other',
                    'payments__deel_advance__repayment_issues',
                    'payments__deel_advance__request_status_/_rejection_reason'
                )
                --and ticket.custom_domain is null
                then 'Deel Advance' --#9 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'payments__deel_card__cancel_card',
                    'payments__deel_card__card restrictions__atm_withdrawals',
                    'payments__deel_card__card restrictions__limits',
                    'payments__deel_card__card restrictions__supported_methods',
                    'payments__deel_card__card restrictions__unsupported_merchants',
                    'payments__deel_card__card_delivery',
                    'payments__deel_card__card_replacement/card_cancellation',
                    'payments__deel_card__card_verification_issues',
                    'payments__deel_card__eligibility_issues/questions',
                    'payments__deel_card__feedback/request',
                    'payments__deel_card__fees_or_fx',
                    'payments__deel_card__funds_missing_from_wallet',
                    'payments__deel_card__general_information',
                    'payments__deel_card__how_to_fund_or_withdraw_balance_from_card',
                    'payments__deel_card__incident/outage',
                    'payments__deel_card__other',
                    'payments__deel_card__physical_card_availability',
                    'payments__deel_card__refund_did_not_arrive_to_wallet',
                    'payments__deel_card__switch_to_mastercard__eligibility_change',
                    'payments__deel_card__switch_to_mastercard__eligible_user',
                    'payments__deel_card__switch_to_mastercard__ineligible_user',
                    'payments__deel_card__transactions__disputes',
                    'payments__deel_card__transactions__otp_issues',
                    'payments__deel_card__transactions__refunds',
                    'payments__deel_card__transactions__transaction_failed',
                    'payments__deel_card__transactions__transaction_issues',
                    'payments__deel_card__transactions__transaction_report_request',
                    'payments__deel_card__transactions_issues',
                    'payments__deel_card__verification__information_update',
                    'payments__deel_card__verification__verification_issues'
                )
                --and ticket.custom_domain is null
                then 'Deel Card' --#30 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'eor__client__msa/sow_redlining',
                    'eor__client__payroll_adjustment',
                    'eor__client__terminating_a_contract',
                    'eor__employee__change_personal_information',
                    'eor__employee__employee_app_issue',
                    'eor__employee__employment_agreement_question_or_issue',
                    'eor__employee__feedback/request',
                    'eor__employee__other',
                    'eor__employee__payroll_adjustments',
                    'eor__employee__payslip_availibility',
                    'eor__employee__payslip_payment_question_or_issue',
                    'eor__managing_existing_contract__client_tools__deposit_refund',
                    'eor__managing_existing_contract__client_tools__termination_of_contracts',
                    'eor__managing_existing_contract__client_tools__tracking_termination_status',
                    'eor__managing_existing_contract__employee_tools__benefit_of_pensions_issues',
                    'eor__managing_existing_contract__employee_tools__time-off_requests',
                    'eor__managing_existing_contract__eor_invoices__invoice_detail_request_salary_calculation_pro_rated',
                    'eor__managing_existing_contract__health_benefits__contribution_changes',
                    'eor__managing_existing_contract__health_benefits__enrollment_questions_or_issues',
                    'eor__managing_existing_contract__health_benefits__other',
                    'eor__managing_existing_contract__health_benefits__payout__allowance_wasn\'t_paid_to_employee',
                    'eor__managing_existing_contract__payroll__payroll_adjustment__amount_to_add_to_adjustment',
                    'eor__managing_existing_contract__payroll__payroll_adjustment__cutoff_and_payout_date__confirmation_of_date',
                    'eor__managing_existing_contract__payroll__payroll_adjustment__cutoff_and_payout_date__request_include_adjustment_after_cutoff',
                    'eor__managing_existing_contract__payroll__payroll_adjustment__product_guidance__cancel_or_remove_items',
                    'eor__managing_existing_contract__payroll__payroll_adjustment__product_guidance__use_case',
                    'eor__managing_existing_contract__payroll__payroll_adjustment_product_guidance',
                    'eor__managing_existing_contract__payroll_adjustment',
                    'eor__managing_existing_contract__payroll_adjustment__general_guidance',
                    'eor__managing_existing_contract__payslip__item_salary_calculation_pro_rated',
                    'eor__employee__bank_information_change',
                    'eor__managing_existing_contract__pension__enrollment_questions_or_issues',
                    'eor__managing_existing_contract__pension__other',
                    'eor__managing_existing_contract__terminations__deposit_refund',
                    'eor__managing_existing_contract__terminations__final_payment_breakdown',
                    'eor__managing_existing_contract__terminations__initiating_a_termination_request',
                    'eor__managing_existing_contract__terminations__other',
                    'eor__managing_existing_contract__terminations__tracking_termination_status',
                    'eor__managing_existing_contract__time-off__other_leaves',
                    'eor__managing_existing_contract__time-off__parental/maternal_leaves',
                    'eor__managing_existing_contract__time-off__pto',
                    'eor__managing_existing_contract__time-off__public_holidays',
                    'eor__managing_existing_contract__time-off__sick_leaves',
                    'eor__other__',
                    'eor__setup_stage__employee__employment_letter_requests',
                    'eor__managing_existing_contract__eor_invoices__management_fee_and_other_fees',
                    'eor__managing_existing_contract__terminations__requesting_a_termination_related_document',
                    'eor__managing_existing_contract__resignations__initiating_a_resignation_request',
                    'eor__managing_existing_contract__resignations__tracking_resignation_status',
                    'eor__managing_existing_contract__resignations__requesting_a_resignation_related_document',
                    'eor__managing_existing_contract__eor_reports',
                    'eor__managing_existing_contract__additional_services_and_extra__reports',
                    'eor__managing_existing_contract__terminations_and_resignations__deposit_refund',
                    'eor__managing_existing_contract__terminations_and_resignations__resignations__initiating_a_resignation_request',
                    'eor__managing_existing_contract__terminations_and_resignations__resignations__requesting_a_resignation_related_document',
                    'eor__managing_existing_contract__terminations_and_resignations__resignations__tracking_resignation_status',
                    'eor__managing_existing_contract__terminations_and_resignations__terminations__initiating_a_termination_request',
                    'eor__managing_existing_contract__terminations_and_resignations__terminations__requesting_a_termination_related_document',
                    'eor__managing_existing_contract__terminations_and_resignations__terminations__tracking_termination_status'
                )
                --and ticket.custom_domain is null
                then 'EOR Active contracts & Terminations' --#50 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'eor__employee__benefits_question_or_issue',
                    'eor__managing_existing_contract__health_benefits__coverage_questions',
                    'eor__managing_existing_contract__health_benefits__opt-out_request',
                    'eor__managing_existing_contract__health_benefits__payout__allowance_wasn_t_paid_to_employee',
                    'eor__managing_existing_contract__health_benefits__payout__contribution_changes',
                    'eor__managing_existing_contract__health_benefits__payout__incorrect_payment_amount',
                    'eor__managing_existing_contract__health_benefits__plan_change',
                    'eor__managing_existing_contract__pension__contribution_changes',
                    'eor__managing_existing_contract__pension__coverage_questions',
                    'eor__managing_existing_contract__pension__opt-out_request',
                    'eor__managing_existing_contract__health_benefits__enrollment_questions',
                    'eor__managing_existing_contract__health_benefits_and_pension__health_benefits__coverage_questions',
                    'eor__managing_existing_contract__health_benefits_and_pension__health_benefits__opt-out_request',
                    'eor__managing_existing_contract__health_benefits_and_pension__health_benefits__payout__contribution_changes',
                    'eor__managing_existing_contract__health_benefits_and_pension__health_benefits__payout__incorrect_payment_amount',
                    'eor__managing_existing_contract__health_benefits_and_pension__health_benefits__plan_change',
                    'eor__managing_existing_contract__health_benefits_and_pension__pension__contribution_changes',
                    'eor__managing_existing_contract__health_benefits_and_pension__pension__coverage_questions',
                    'eor__managing_existing_contract__health_benefits_and_pension__pension__opt-out_request',
                    'eor__managing_existing_contract__pension__enrollment_questions'
                )
                --and ticket.custom_domain is null
                then 'Benefits' --#10 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'eor__before_the_setup__eor_country_availability',
                    'eor__before_the_setup__general_country_information',
                    'eor__before_the_setup__general_country_information__benefits/timeoff/holidays/extra_details',
                    'eor__before_the_setup__general_country_information__employee_onboarding_requirements',
                    'eor__before_the_setup__general_country_information__hiring_and_payment_requirements',
                    'eor__before_the_setup__general_country_information__hiring_cost_details',
                    'eor__before_the_setup__providing_ea_templates',
                    'eor__client__amendment_of_a_contract',
                    'eor__client__eor_partner_requests',
                    'eor__client__feedback/request',
                    'eor__client__other',
                    'eor__client__quote_status_or_inquiry',
                    'eor__client__setting_up_a_contract',
                    'eor__employee__compliance_documents',
                    'eor__setup_stage__employee_onboarding__agreement_not_sent',
                    'eor__setup_stage__employee_onboarding__agreement_with_incorrect_details',
                    'eor__setup_stage__employee_onboarding__employment_letter_requests',
                    'eor__setup_stage__employee_onboarding__medical_checks',
                    'eor__setup_stage__employee_onboarding__onboarding_compliance_documents',
                    'eor__setup_stage__employee_onboarding__onboarding_compliance_documents__clarification/assistance_to_fill_out_form',
                    'eor__setup_stage__employee_onboarding__onboarding_compliance_documents__options_expired/non-availabe_doc',
                    'eor__setup_stage__employee_onboarding__onboarding_compliance_documents__product_assintance_or_tech_issues',
                    'eor__setup_stage__employee_onboarding__onboarding_compliance_documents__status_or_rejection_reason',
                    'eor__setup_stage__employee_signup_to_deel__access_to_employee_app',
                    'eor__setup_stage__employee_signup_to_deel__personal_information_changes',
                    'eor__setup_stage__employee_signup_to_deel__welcome_email',
                    'eor__setup_stage__initial_setup__employee_agreement_amendment_request__redlining_',
                    'eor__setup_stage__initial_setup__employee_agreement_clauses_clarification',
                    'eor__setup_stage__initial_setup__msa/sow_clarification',
                    'eor__setup_stage__initial_setup__setting_up_fte_contract_overview',
                    'eor__setup_stage__quote__adjusting_management_fee',
                    'eor__setup_stage__quote__deposit_-_common_questions/issues',
                    'eor__setup_stage__quote__quote_items_clarification',
                    'eor__setup_stage__employee_onboarding__onboarding_compliance_documents__options_expired/non-available_doc',
                    'eor__setup_stage__employee_onboarding__onboarding_compliance_documents__product_assistance_or_tech_issues',
                    'eor__setup_stage__employee_onboarding__onboarding_compliance_documents__clarifications_or_enquiries',
                    'eor__setup_stage__employee_onboarding__onboarding_assistance_to_fill_out_form_on_employee_app',
                    'eor__before_the_setup__general_country_information__hiring_requirements_and_contract_terms',
                    'eor__before_the_setup__general_country_information__hiring_cost_details_and_payment_requirements'
                ) --and ticket.custom_domain is null
                then 'EOR Onboarding' --#34 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'eor__managing_existing_contract__amendments__cancel_amendment',
                    'eor__managing_existing_contract__amendments__initate_amendment_request',
                    'eor__managing_existing_contract__amendments__off-platform_amendments',
                    'eor__managing_existing_contract__amendments__start_date_amendment',
                    'eor__managing_existing_contract__amendments__status_of_amendment',
                    'eor__managing_existing_contract__client_tools__amendments',
                    'eor__managing_existing_contract__client_tools__off-platform_amendments',
                    'eor__managing_existing_contract__client_tools__status_of_amendment',
                    'eor__setup_stage__client__adjusting_management_fees_on_quotes',
                    'eor__setup_stage__client__common_questions/issues',
                    'eor__setup_stage__client__msa/sow_clarification',
                    'eor__setup_stage__client__quote_items_clarification',
                    'eor__setup_stage__client__requests_to_change_msa/sow__redlining_',
                    'eor__setup_stage__client__setting_up_fte_contract_overview',
                    'eor__setup_stage__employee__agreement_not_sent',
                    'eor__setup_stage__employee__agreement_with_incorrect_details',
                    'eor__setup_stage__employee__clauses_clarification',
                    'eor__setup_stage__employee__compliance_documents',
                    'eor__setup_stage__employee__compliance_documents__onboarding_documents',
                    'eor__setup_stage__employee__employee_agreement_amendment_request__redlining_',
                    'eor__setup_stage__employee__personal_information_changes',
                    'eor__setup_stage__employee_onboarding__compliance_documents',
                    'eor__setup_stage__employee_onboarding__personal_information_changes',
                    'eor__setup_stage__initial_setup__requests_to_change_msa/sow__redlining_'
                )
                --and ticket.custom_domain is null
                --#25 in Root Cause Revamp List - eor__setup_stage__client__requests_to_change_msa/sow__redlining_ is dup in list
                then 'EOR Amendements'
            when
                ticket_his.value in (
                    'contractor_contracts__managing__dpa_agreements',
                    'contractor_contracts__managing__equipment_agreements',
                    'contractor_contracts__managing__stock_options',
                    'eor__employee__stock_options',
                    'extra__hofy__equipment_questions',
                    'extra__hofy__hofy_support',
                    'extra__hofy__requesting_equipment',
                    'extra__wework__activation_questions/issues',
                    'extra__wework__cancellations',
                    'extra__wework__wework_questions',
                    'integrations__hofy__equipment_questions',
                    'integrations__hofy__hofy_support',
                    'integrations__hofy__invoices',
                    'integrations__hofy__requesting_equipment',
                    'integrations__hofy__returning_equipment',
                    'integrations__wework__activation_questions/issues',
                    'integrations__wework__cancellations',
                    'integrations__wework__invoices',
                    'integrations__wework__usage',
                    'integrations__wework__wework_questions',
                    'product_general__perks__code_not_working',
                    'product_general__perks__general_question_on_an_active_perk',
                    'product_general__perks__other',
                    'contractor_contracts__managing__extras_and_other__equipment_agreements'
                )
                --and ticket.custom_domain is null
                then 'Contracts - Extra' --#23 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'global__payroll__general__other',
                    'global__payroll__setup',
                    'global_payroll__client_question__country_availability',
                    'global_payroll__client_question__country_specific_compliance',
                    'global_payroll__client_question__other',
                    'global_payroll__client_question__payments',
                    'global_payroll__client_question__payroll',
                    'global_payroll__country_specific',
                    'global_payroll__documentation_collection',
                    'global_payroll__employee__details_update',
                    'global_payroll__employee_onboarding',
                    'global_payroll__employee_question__details_update',
                    'global_payroll__employee_question__payslip__other',
                    'global_payroll__employee_question__payslip__salary_calculation',
                    'global_payroll__general__country_specific',
                    'global_payroll__general__hr',
                    'global_payroll__general__inquiry',
                    'global_payroll__general__legal',
                    'global_payroll__general__new_country_request',
                    'global_payroll__general_inquiry',
                    'global_payroll__legal',
                    'global_payroll__onboarding__employee_onboarding',
                    'global_payroll__onboarding__entity_onboarding',
                    'global_payroll__payroll___payments',
                    'global_payroll__payroll___payments__client_payroll_questions/issues',
                    'global_payroll__payroll___payments__employee_payment_questions',
                    'global_payroll__payslip__other',
                    'global_payroll__payslip__salary_calculation',
                    'global_payroll__reports___adjustments',
                    'gp__general__country_availability',
                    'gp__general__country_specific_compliance_',
                    'gp__general__other',
                    'gp__payment_question__client_payment_questions/issues',
                    'gp__payroll_question__payroll_question_by_client'
                )
                --and ticket.custom_domain is null
                then 'Global Payroll' --#34 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'product_general__demo_call__scheduling_a_demo_call_-_apac',
                    'product_general__demo_call__scheduling_a_demo_call_-_emea',
                    'product_general__demo_call__scheduling_a_demo_call_-_nam_/_latam',
                    'product_general__global_hiring_toolkit__general_information',
                    'product_general__partnership_offerrings__partnership_offering',
                    'product_general__referrals_functionality__feedback/request',
                    'product_general__referrals_functionality__general_information_or_question',
                    'product_general__referrals_functionality__other'
                )
                --and ticket.custom_domain is null
                then 'Growth' --#8 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'hris__employee_app__coworker_profile_page',
                    'hris__employee_app__home_page',
                    'hris__employee_app__profile_page',
                    'hris__employee_app__public_people_list',
                    'hris__employee_app__search_and_filters',
                    'hris__offboarding_flow__final_paycheck',
                    'hris__offboarding_flow__offboarding_timeline',
                    'hris__offboarding_flow__responsibility_transfer',
                    'hris__offboarding_flow__review_and_finish',
                    'hris__offboarding_flow__termination details',
                    'hris__offboarding_flow__work_email',
                    'hris__onboarding_flow__work_email',
                    'hris_employee_app_feedback/request',
                    'hris_employee_app_other',
                    'hris_offboarding_flow_feedback/request',
                    'hris_offboarding_flow_other'
                )
                --and ticket.custom_domain is null
                then 'HRIS Automation' --#16 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'contractor_contracts__managing__contract_list_buttons_and_ui',
                    'contractor_contracts__people_list__find_contract_payment_details',
                    'contractor_contracts__people_list__general_question',
                    'contractor_contracts__people_list__product_feedback_',
                    'contractor_contracts__people_list__return_to_contracts_view',
                    'hris__direct_employee__creation__create_profile_and_invite_section',
                    'hris__direct_employee__creation__employee_section',
                    'hris__direct_employee__creation__employment_agreement_section',
                    'hris__direct_employee__creation__ob_section',
                    'hris__direct_employee__creation__review_and_finish_section',
                    'hris__direct_employee__creation__terms_section',
                    'hris__direct_employee__onboarding__address',
                    'hris__direct_employee__onboarding__employee_homepage',
                    'hris__direct_employee__onboarding__onboarding_checklist_additional_details',
                    'hris__direct_employee__onboarding__onboarding_checklist_bank_details',
                    'hris__direct_employee__onboarding__onboarding_checklist_completion_modal',
                    'hris__direct_employee__onboarding__password_creation',
                    'hris__direct_employee__onboarding__personal_details',
                    'hris__feedback/request',
                    'hris__people__profile__benefits',
                    'hris__people__profile__contracts',
                    'hris__people__profile__coworking',
                    'hris__people__profile__direct_manager_and_direct_reports',
                    'hris__people__profile__documents',
                    'hris__people__profile__employment_information_and_location',
                    'hris__people__profile__equipment',
                    'hris__people__profile__payments_and_expenses',
                    'hris__people__profile__personal_information',
                    'hris__people__profile__stock_options',
                    'hris__people__profile__time_off',
                    'hris__people_list__feedback/request', 'hris__people_list__hiring_types',
                    'hris__people_list__other',
                    'hris__people_list__payments',
                    'hris__people_list__people_summary_report',
                    'hris__people_list__search_and_filters',
                    'hris__people_list__statuses',
                    'hris__profile_edits__contract_details',
                    'hris__profile_edits__direct_manager',
                    'hris__profile_edits__direct_reports',
                    'hris__profile_edits__employment_information',
                    'hris__profile_edits__location',
                    'hris__profile_edits__personal_information',
                    'hris_direct_employee_creation_feedback/request',
                    'hris_direct_employee_creation_other',
                    'hris_direct_employee_onboarding_feedback/request',
                    'hris_direct_employee_onboarding_other',
                    'hris_fees_and_invoices',
                    'hris_profile_edits_feedback/request',
                    'hris_profile_edits_other',
                    'hris_reports',
                    'hris_reports_feedback/request',
                    'hris_reports_other',
                    'product_general__reports__feedback/request',
                    'product_general__reports__general_information',
                    'product_general__reports__issue_with_an_exisitng_report',
                    'product_general__reports__other'
                )
                --and ticket.custom_domain is null
                then 'HRIS Core' --#57 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'account__log_in__system_downtime',
                    'compliance__approval',
                    'compliance__rejection',
                    'customer_success__calendar_event_notification',
                    'g2__contractor_temp', 'global_payroll__entity_onboarding',
                    'global_payroll__hr',
                    'global_payroll__new_country_request',
                    'global_payroll__special_payments',
                    'other__csm_account_transition',
                    'other__duplicate_conversation__duplicate_conversation',
                    'other__internal_email',
                    'other__random/spam__random/spam',
                    'other__user_s_issue_or_question_is_unclear',
                    'other__user_is_non-responsive_from_the_initial_message',
                    'product_general__general_info__country_availibility',
                    'product_general__general_info__general',
                    'product_general__general_info__job/career_options',
                    'product_general__general_info__service_fees_inquiry',
                    'product_general__insurance__general_information_or_questions',
                    'product_general__insurance__not_able_to_request_a_quote',
                    'product_general__insurance__other',
                    'product_general__other__other',
                    'roots__set_up',
                    'roots__syncing_issues',
                    'sorted__general_questions',
                    'contractor_contracts__sorted_contractor_experience__sorted_general_questions',
                    'product_general__extra__insurance'
                )
                --and ticket.custom_domain is null
                then 'Other' --#26 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'integrations__bamboohr__feedback/request',
                    'integrations__bamboohr__other',
                    'integrations__bamboohr__setting_up_the_integration',
                    'integrations__bamboohr__syncing_issues',
                    'integrations__expensify__setting_up_the_integration',
                    'integrations__expensify__syncing_issues',
                    'integrations__google_workspace__setting_up_the_integration',
                    'integrations__google_workspace__syncing_issues',
                    'integrations__hibob__feedback_request',
                    'integrations__hibob__setting_up_the_integration',
                    'integrations__hibob__syncing_issues',
                    'integrations__microsoft_azure_ad',
                    'integrations__netsuite__feedback/request',
                    'integrations__netsuite__other',
                    'integrations__netsuite__setting_up_the_integration',
                    'integrations__netsuite__syncing_issues',
                    'integrations__okta',
                    'integrations__onelogin',
                    'integrations__other__feedback/request',
                    'integrations__other__other',
                    'integrations__quickbooks__qbo___setting_up_the_integration',
                    'integrations__quickbooks__qbo___syncing_issues',
                    'integrations__quickbooks__qbo___feedback/request',
                    'integrations__quickbooks__qbo___other',
                    'integrations__roots__setting_up_the_integration',
                    'integrations__roots__syncing_issues',
                    'integrations__roots_feedback/request',
                    'integrations__saml',
                    'integrations__sso_other',
                    'integrations__xero__feedback/request',
                    'integrations__xero__other',
                    'integrations__xero__setting_up_the_integration',
                    'integrations__xero__syncing_issues',
                    'integrations__sso',
                    'integrations__ats',
                    'integrations__expense_management',
                    'integrations__user_management',
                    'integrations__bamboohr',
                    'integrations__hibob',
                    'integrations__netsuite',
                    'integrations__quickbooks',
                    'integrations__xero',
                    'api_and_integrations__integrations__ats',
                    'api_and_integrations__integrations__bamboohr',
                    'api_and_integrations__integrations__expense_management',
                    'api_and_integrations__integrations__hibob',
                    'api_and_integrations__integrations__netsuite',
                    'api_and_integrations__integrations__quickbooks',
                    'api_and_integrations__integrations__sso',
                    'api_and_integrations__integrations__user_management',
                    'api_and_integrations__integrations__xero'
                )
                --and ticket.custom_domain is null
                then 'Integrations' --#33 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'eor__client__visa_availibility_or_inquiry',
                    'eor__employee_visa__requesting_visa_sponsorship',
                    'eor__employee_visa__uploading_visa_or_proof_of_work_documents',
                    'eor__employee_visa__visa_for_business_travel',
                    'eor__employee_visa__visa_invoicing',
                    'eor__employee_visa__visa_sponsorship_request_status',
                    'eor__employee_visa__visa_termination',
                    'eor__setup_stage__client__requesting_visa_sponsorship',
                    'eor__setup_stage__employee__compliance_documents__visa_or_proof_of_work_documents',
                    'eor__setup_stage__employee_visa__requesting_visa_sponsorship',
                    'eor__setup_stage__employee_visa__uploading_visa_or_proof_of_work_documents',
                    'eor__setup_stage__employee_visa__visa_for_business_travel',
                    'eor__setup_stage__employee_visa__visa_invoicing',
                    'eor__setup_stage__employee_visa__visa_sponsorship_request_status',
                    'eor__setup_stage__employee_visa__visa_termination',
                    'eor__setup_stage__employee_visa__requirements_for_vacation',
                    'eor__setup_stage__employee_visa__visa_denied',
                    'eor__before_the_setup__general_country_information__employee_visa_requirements',
                    'eor__employee_visa__visa_support__business_travel',
                    'eor__employee_visa__visa_support__general_eligibility',
                    'eor__employee_visa__visa_support__personal_travel_or_vacation',
                    'eor__employee_visa__visa_support__visa_denied'
                )
                --and ticket.custom_domain is null
                then 'EOR Mobility' --#15 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'account__client_setup__edd_verification',
                    'account__contractor_setup__account_verification',
                    'account__contractor_setup__changing_personal_details',
                    'account__contractor_setup__compliance_documents',
                    'account__contractor_setup__general_information_or_questions',
                    'account__contractor_setup__signup_before_invite__forex',
                    'account__contractor_setup__signup_before_invite__general',
                    'account__general__other',
                    'account__verifications__contractor_verification__details_on_existing_manual_verification_request',
                    'account__verifications__contractor_verification__failed_veriff_verification',
                    'account__verifications__contractor_verification__general_verification_related_questions',
                    'account__verifications__contractor_verification__unable_to_submit_manual_verification',
                    'compliance__client_verification___edd2',
                    'compliance__edd_1',
                    'compliance__edd_2',
                    'compliance__kyc_approval',
                    'contractor_contracts___background_check_request',
                    'eor__setup_stage__employee__access_to_employee_app',
                    'eor__setup_stage__employee_onboarding__access_to_employee_app',
                    'other__soc2_and_soc3_request',
                    'sso__okta',
                    'sso__onelogin',
                    'sso__other',
                    'account__contractor_setup__compliance_documents__requirement_necessity_or_unable_to_provide',
                    'account__contractor_setup__compliance_documents__assistance_to_fill_out_document',
                    'account__contractor_setup__compliance_documents__platform_assistance_or_tech_issues',
                    'account__contractor_setup__signup_before_invite',
                    'account__onboarding__mass_onboarding__hris_flow',
                    'account__onboarding__onboarding_tracker_issues'
                )
                --and ticket.custom_domain is null
                then 'Account Onboarding' --#28 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'account__general__email_change',
                    'account__general__email_verification',
                    'account__general__feedback/request',
                    'account__log_in__other',
                    'account__log_in__password_reset_issues'
                )
                --or ticket.custom_domain = 'log-in___email_domain'
                then 'Log-in & Email' --#5 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'customer_success___employee_partner_migration',
                    'customer_success__churn_risk',
                    'customer_success__client_relationship_check_in_or_follow_up',
                    'customer_success__expansion_request',
                    'customer_success__introduction_email',
                    'customer_success__meeting_follow_up',
                    'customer_success__meeting_request',
                    'customer_success__norah_feedback/escalation',
                    'customer_success__onboarding__check_in',
                    'customer_success__onboarding__contract_building',
                    'customer_success__onboarding__country_specific_query',
                    'customer_success__onboarding__handoff',
                    'customer_success__onboarding__initial_training',
                    'customer_success__onboarding__payments_query',
                    'customer_success__onboarding__scheduling_meeting',
                    'customer_success__onboarding__training_reinforcement',
                    'customer_success__partner_request',
                    'customer_success__payment_reminder',
                    'customer_success__qbr_meeting_request',
                    'customer_success__termination_status'
                )
                --and ticket.custom_domain is null
                then 'Customer Success' --#20 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'eor__managing_existing_contract__eor_invoices__invoice_detail_request_management_fee_discrepancy',
                    'payments__client_payments__auto-payment_issues',
                    'payments__client_payments__bank_details_information',
                    'payments__client_payments__emails/notifications_issues',
                    'payments__client_payments__eta_for_payment_to_reach_deel',
                    'payments__client_payments__failed_payment_/_payment_issue',
                    'payments__client_payments__failed_payment_/_payment_issue__bank_transfer',
                    'payments__client_payments__failed_payment_/_payment_issue__brex',
                    'payments__client_payments__failed_payment_/_payment_issue__coinbase',
                    'payments__client_payments__failed_payment_/_payment_issue__credit/debit_card',
                    'payments__client_payments__failed_payment_/_payment_issue__direct_debit__ach_usd',
                    'payments__client_payments__failed_payment_/_payment_issue__direct_debit__bacs_gbp',
                    'payments__client_payments__failed_payment_/_payment_issue__direct_debit__becs_aud',
                    'payments__client_payments__failed_payment_/_payment_issue__direct_debit__pad_cad',
                    'payments__client_payments__failed_payment_/_payment_issue__direct_debit__sepa_eur',
                    'payments__client_payments__failed_payment_/_payment_issue__mercury',
                    'payments__client_payments__failed_payment_/_payment_issue__wise',
                    'payments__client_payments__feedback/request',
                    'payments__client_payments__fees_or_fx',
                    'payments__client_payments__general_information_of_payments_on_deel',
                    'payments__client_payments__invoice_questions',
                    'payments__client_payments__off-cycle_payments',
                    'payments__client_payments__other',
                    'payments__client_payments__other_payment_issue__auto-payment',
                    'payments__client_payments__other_payment_issue__deel_reference',
                    'payments__client_payments__other_payment_issue__duplicate_payment',
                    'payments__client_payments__other_payment_issue__incident/outage',
                    'payments__client_payments__other_payment_issue__overdue_payment',
                    'payments__client_payments__other_payment_issue__overpayment/underpayment',
                    'payments__client_payments__other_payment_issue__statements/receipts',
                    'payments__client_payments__overdue_payments_issues',
                    'payments__client_payments__payment_amount_inquiry',
                    'payments__client_payments__payment_cancellation_request',
                    'payments__client_payments__payment_issues',
                    'payments__client_payments__receipt_issues/questions',
                    'payments__client_payments__refunds',
                    'payments__client_payments__setting_up_a_payment_method',
                    'payments__contractor_withdrawals__estimate_for_payment_to_be_on_balance__client_paid_late',
                    'payments__contractor_withdrawals__negative_balance_client_payment_failed',
                    'payments__client_payments__client_balances',
                    'payments__client_payments__billing_credits',
                    'payments__client_payments__invoice_availability_date',
                    'payments__client_payments__contractor_payments_status'
                )
                --and ticket.custom_domain is null
                then 'Client Invoices' --#39 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'payments__early_withdrawal__cancellation_request',
                    'payments__early_withdrawal__eligibility_issues',
                    'payments__early_withdrawal__fees_or_fx',
                    'payments__early_withdrawal__incident/outage',
                    'payments__early_withdrawal__withdrawal_issue'
                )
                --or ticket.custom_domain = 'early_withdrawals_domain'
                then 'Early Withdrawals' --#5 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'eor__managing_existing_contract__eor_invoices__invoice_detail_request_management_fee_discrepancy',
                    'payments__client_payments__auto-payment_issues',
                    'payments__client_payments__bank_details_information',
                    'payments__client_payments__emails/notifications_issues',
                    'payments__client_payments__eta_for_payment_to_reach_deel',
                    'payments__client_payments__failed_payment_/_payment_issue',
                    'payments__client_payments__failed_payment_/_payment_issue__bank_transfer',
                    'payments__client_payments__failed_payment_/_payment_issue__brex',
                    'payments__client_payments__failed_payment_/_payment_issue__coinbase',
                    'payments__client_payments__failed_payment_/_payment_issue__credit/debit_card',
                    'payments__client_payments__failed_payment_/_payment_issue__direct_debit__ach_usd',
                    'payments__client_payments__failed_payment_/_payment_issue__direct_debit__bacs_gbp',
                    'payments__client_payments__failed_payment_/_payment_issue__direct_debit__becs_aud',
                    'payments__client_payments__failed_payment_/_payment_issue__direct_debit__pad_cad',
                    'payments__client_payments__failed_payment_/_payment_issue__direct_debit__sepa_eur',
                    'payments__client_payments__failed_payment_/_payment_issue__mercury',
                    'payments__client_payments__failed_payment_/_payment_issue__wise',
                    'payments__client_payments__feedback/request',
                    'payments__client_payments__fees_or_fx',
                    'payments__client_payments__general_information_of_payments_on_deel',
                    'payments__client_payments__invoice_questions',
                    'payments__client_payments__off-cycle_payments',
                    'payments__client_payments__other',
                    'payments__client_payments__other_payment_issue__auto-payment',
                    'payments__client_payments__other_payment_issue__deel_reference',
                    'payments__client_payments__other_payment_issue__duplicate_payment',
                    'payments__client_payments__other_payment_issue__incident/outage',
                    'payments__client_payments__other_payment_issue__overdue_payment',
                    'payments__client_payments__other_payment_issue__overpayment/underpayment',
                    'payments__client_payments__other_payment_issue__statements/receipts',
                    'payments__client_payments__overdue_payments_issues',
                    'payments__client_payments__payment_amount_inquiry',
                    'payments__client_payments__payment_cancellation_request',
                    'payments__client_payments__payment_issues',
                    'payments__client_payments__receipt_issues/questions',
                    'payments__client_payments__refunds',
                    'payments__client_payments__setting_up_a_payment_method',
                    'payments__contractor_withdrawals__estimate_for_payment_to_be_on_balance__client_paid_late',
                    'payments__contractor_withdrawals__negative_balance_client_payment_failed',
                    'payments__client_payments__client_balances',
                    'payments__client_payments__billing_credits',
                    'payments__client_payments__invoice_availability_date',
                    'payments__client_payments__contractor_payments_status'
                )
                --and ticket.custom_domain is null
                then 'Client Invoices' --#39 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'payments__early_withdrawal__cancellation_request',
                    'payments__early_withdrawal__eligibility_issues',
                    'payments__early_withdrawal__fees_or_fx',
                    'payments__early_withdrawal__incident/outage',
                    'payments__early_withdrawal__withdrawal_issue'
                )
                --and ticket.custom_domain is null
                then 'Early Withdrawals' --#5 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'eor__managing_existing_contract__employee_tools__payslip_availability',
                    'eor__managing_existing_contract__payroll__missing_items_in_payroll__missing_salary_payment',
                    'eor__managing_existing_contract__payroll__missing_salary_payment',
                    'eor__managing_existing_contract__payslip__other',
                    'eor__managing_existing_contract__payslip__payslip_availability',
                    'eor__managing_existing_contract__payslip__payslip_availability/missing_payslip',
                    'payments__employee_payroll__missing_salary_payment'
                )
                --and ticket.custom_domain is null
                then 'EOR Payout' --#7 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'payments__contractor_withdrawals__auto-withdrawal_issues',
                    'payments__contractor_withdrawals__document_request__firc/noc',
                    'payments__contractor_withdrawals__document_request__mt103',
                    'payments__contractor_withdrawals__document_request__other',
                    'payments__contractor_withdrawals__duplicate/incorrect_payment_received_from_client',
                    'payments__contractor_withdrawals__emails/notifications_issues',
                    'payments__contractor_withdrawals__estimate_for_payment_to_be_on_balance',
                    'payments__contractor_withdrawals__estimate_for_payment_to_be_on_balance__before_payday',
                    'payments__contractor_withdrawals__feedback/request',
                    'payments__contractor_withdrawals__fees_or_rates_questions/issues',
                    'payments__contractor_withdrawals__general__adding_withdrawal_reference/description',
                    'payments__contractor_withdrawals__general__balance_to_be_withdrawn_after_30days',
                    'payments__contractor_withdrawals__general__supported_methods_country_currency_banks',
                    'payments__contractor_withdrawals__general__withdrawal_flow/how-to_withdraw',
                    'payments__contractor_withdrawals__general__withdrawals_to_third_party_account',
                    'payments__contractor_withdrawals__incident/outage',
                    'payments__contractor_withdrawals__mt103_request',
                    'payments__contractor_withdrawals__other',
                    'payments__contractor_withdrawals__request_for_deel_intermediary/bank_details',
                    'payments__contractor_withdrawals__setting_up_a_withdrawal_-_bank_transfer',
                    'payments__contractor_withdrawals__setting_up_a_withdrawal_-_binance',
                    'payments__contractor_withdrawals__setting_up_a_withdrawal_-_coinbase',
                    'payments__contractor_withdrawals__setting_up_a_withdrawal_-_general_info',
                    'payments__contractor_withdrawals__setting_up_a_withdrawal_-_payoneer',
                    'payments__contractor_withdrawals__setting_up_a_withdrawal_-_paypal',
                    'payments__contractor_withdrawals__setting_up_a_withdrawal_-_paysend',
                    'payments__contractor_withdrawals__setting_up_a_withdrawal_-_revolut',
                    'payments__contractor_withdrawals__setting_up_a_withdrawal_-_wise',
                    'payments__contractor_withdrawals__swift_changes__inquiry',
                    'payments__contractor_withdrawals__unathorized_withdrawal/not_recognized',
                    'payments__contractor_withdrawals__withdrawal_cancellation',
                    'payments__contractor_withdrawals__withdrawal_eta_-_binance',
                    'payments__contractor_withdrawals__withdrawal_eta_-_coinbase',
                    'payments__contractor_withdrawals__withdrawal_eta_-_dlocal',
                    'payments__contractor_withdrawals__withdrawal_eta_-_general_info',
                    'payments__contractor_withdrawals__withdrawal_eta_-_jpm',
                    'payments__contractor_withdrawals__withdrawal_eta_-_payoneer',
                    'payments__contractor_withdrawals__withdrawal_eta_-_paypal',
                    'payments__contractor_withdrawals__withdrawal_eta_-_paysend',
                    'payments__contractor_withdrawals__withdrawal_eta_-_revolut',
                    'payments__contractor_withdrawals__withdrawal_eta_-_wise',
                    'payments__contractor_withdrawals__withdrawal_issue_-_binance',
                    'payments__contractor_withdrawals__withdrawal_issue_-_coinbase',
                    'payments__contractor_withdrawals__withdrawal_issue_-_dlocal',
                    'payments__contractor_withdrawals__withdrawal_issue_-_general_info',
                    'payments__contractor_withdrawals__withdrawal_issue_-_jpm',
                    'payments__contractor_withdrawals__withdrawal_issue_-_payoneer',
                    'payments__contractor_withdrawals__withdrawal_issue_-_paypal',
                    'payments__contractor_withdrawals__withdrawal_issue_-_paysend',
                    'payments__contractor_withdrawals__withdrawal_issue_-_revolut',
                    'payments__contractor_withdrawals__withdrawal_issue_-_wise',
                    'payments__early_withdrawal__feedback/request',
                    'payments__early_withdrawal__fees_mismatch',
                    'payments__early_withdrawal__general_information',
                    'payments__early_withdrawal__other',
                    'payments__other__other'
                ) --and ticket.custom_domain is null
                then 'Withdrawals' --#56 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'eor__managing_existing_contract__payroll__incorrect_payouts__incorrect_gross_salary',
                    'eor__managing_existing_contract__payroll__incorrect_payouts__incorrect_net_salary',
                    'eor__managing_existing_contract__payroll__incorrect_payouts__incorrect_prorata_salary',
                    'eor__managing_existing_contract__payroll__incorrect_payouts__incorrect_taxation',
                    'eor__managing_existing_contract__payroll__incorrect_payouts__incorrectly_taxed_adjustments',
                    'eor__managing_existing_contract__payroll__missing_items_in_payroll__missing_13th/14th_salary',
                    'eor__managing_existing_contract__payroll__missing_items_in_payroll__missing_allowance',
                    'eor__managing_existing_contract__payroll__missing_items_in_payroll__missing_bonus',
                    'eor__managing_existing_contract__payroll__missing_items_in_payroll__missing_expense',
                    'eor__managing_existing_contract__payroll__one-off_payment_request',
                    'eor__managing_existing_contract__payroll__overtime_payment_request',
                    'eor__managing_existing_contract__terminations__final_payout__incorrect_prorata_salary_calculation',
                    'eor__managing_existing_contract__terminations__final_payout__missing_13th/14th_salary',
                    'eor__managing_existing_contract__terminations__final_payout__severance_payout',
                    'eor__managing_existing_contract__terminations__final_payout__vacation_accrual_payout'
                )
                --and ticket.custom_domain is null
                then 'Payroll Payouts' --#15 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'eor__managing_existing_contract__employee_tools__payslip/payment_items_inquiries',
                    'eor__managing_existing_contract__payroll__tax_related_issues',
                    'eor__managing_existing_contract__payslip__incorrect_employee_details',
                    'eor__managing_existing_contract__payslip__item_clarification',
                    'eor__managing_existing_contract__payslip__item_clarification_benefits',
                    'eor__managing_existing_contract__payslip__item_clarification_salary',
                    'eor__managing_existing_contract__payslip__item_clarification_taxation',
                    'eor__managing_existing_contract__payslip__item_salary_calculation_breakdown_request',
                    'eor__managing_existing_contract__payslip__item_salary_clarification_other',
                    'eor__managing_existing_contract__payslip__unknown/dipsuted_deductions',
                    'eor__managing_existing_contract__payslip__unknown/disputed_deductions',
                    'eor__managing_existing_contract__time-off__payment_calculation',
                    'eor__managing_existing_contract__payslip__payslip_missing_from_employee',
                    'eor__managing_existing_contract__time-off__time-off_payment_calculation'
                )
                --and ticket.custom_domain is null
                then 'Payroll Payslips' --#13 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'eor__managing_existing_contract__payroll_adjustment__taxation_question',
                    'eor__managing_existing_contract__payroll_taxes__employee_tax_document',
                    'eor__managing_existing_contract__payroll_taxes__employee_tax_document__tax_declarations',
                    'eor__managing_existing_contract__payroll_taxes__employee_tax_document__year_end_tax_documents',
                    'eor__managing_existing_contract__payroll_taxes__general_country_taxation_question',
                    'eor__managing_existing_contract__payroll_taxes__incorrect_tax_amount',
                    'eor__managing_existing_contract__payroll_taxes__tax_breakdown',
                    'eor__managing_existing_contract__payroll_taxes__tax_breakdown_benefits',
                    'eor__managing_existing_contract__payroll_taxes__tax_breakdown_bonus',
                    'eor__managing_existing_contract__payroll_taxes__tax_breakdown_expenses_and_allowances',
                    'eor__managing_existing_contract__payroll_taxes__tax_breakdown_salary',
                    'eor__managing_existing_contract__payroll_taxes__taxation_on_adjustments'
                )
                --or ticket.custom_domain = 'payroll_taxes_domain'
                then 'Payroll Taxes' --#12 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'eor__managing_existing_contract__client_tools__eor_contract_invoice_questions',
                    'eor__managing_existing_contract__eor_invoices__incorrect_amount',
                    'eor__managing_existing_contract__eor_invoices__incorrect_deposit_amount',
                    'eor__managing_existing_contract__eor_invoices__invoice_detail_request',
                    'eor__managing_existing_contract__eor_invoices__missing_items_from_invoice',
                    'eor__managing_existing_contract__eor_invoices__off-cycle_invoice',
                    'eor__managing_existing_contract__eor_invoices__other_item',
                    'eor__managing_existing_contract__eor_invoices__salary_calculation',
                    'eor__managing_existing_contract__payroll__invoice_items_clarification',
                    'eor__managing_existing_contract__payroll__invoices',
                    'eor__managing_existing_contract__eor_invoices__salary_calculation__general_calculation_dispute',
                    'eor__managing_existing_contract__eor_invoices__payroll_calculation_clarification',
                    'eor__managing_existing_contract__eor_invoices__deposit',
                    'eor_managing_existing_contract_eor_invoices',
                    'eor__managing_existing_contract__eor_invoices__invoice_general_questions_or_issues'
                )
                --or ticket.custom_domain = 'payroll_invoices_domain'
                then 'Payroll Invoices' --#11 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'account__client_setup__changing_personal/company_details',
                    'account__client_setup__setting_permissions_for_team_members',
                    'account__client_setup__setting_up_teams'
                )
                --or ticket.custom_domain = 'organization_management_domain'
                then 'Organization Management' --#3 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'account__contractor_setup__changing_account_type',
                    'account__general__delete_account',
                    'account__general__possible_account_take_over',
                    'account__log_in__2fa_reset',
                    'account__other__other',
                    'contractor_contracts__setup__filling_the_tax_forms',
                    'product_general__notifications__feedback/request',
                    'product_general__notifications__general_info/changes_to_notification_settings',
                    'product_general__notifications__other',
                    'product_general__notifications__remove_from_mailing_list',
                    'product_general__taxes__1099_inquiry_/_submission',
                    'product_general__taxes__feedback/request',
                    'product_general__taxes__form_type_change',
                    'product_general__taxes__general_information',
                    'product_general__taxes__incorrect_amount_on_display',
                    'product_general__taxes__other'
                )
                --or ticket.custom_domain = 'platform_domain'
                then 'Platform' --#16 in Root Cause Revamp List
            when
                ticket_his.value in (
                    'deel_hr__employee_app__coworker_profile_page',
                    'deel_hr__employee_app__home_page',
                    'deel_hr__employee_app__profile_page',
                    'deel_hr__employee_app__public_people_list',
                    'deel_hr__employee_app__search_and_filters',
                    'deel_hr__offboarding_flow__final_paycheck',
                    'deel_hr__offboarding_flow__offboarding_timeline',
                    'deel_hr__offboarding_flow__responsibility_transfer',
                    'deel_hr__offboarding_flow__review_and_finish',
                    'deel_hr__offboarding_flow__termination_details',
                    'deel_hr__offboarding_flow__work_email'
                )
                --or ticket.custom_domain = 'deel_hr_automation_domain'
                then 'Deel HR Automation'
            when
                ticket_his.value in (
                    'contractor_contracts__managing__contract_list_buttons_and_ui',
                    'deel_hr__direct_employee__creation__create_profile_and_invite_section',
                    'deel_hr__direct_employee__creation__employee_section',
                    'deel_hr__direct_employee__creation__employment_agreement_section',
                    'deel_hr__direct_employee__creation__ob_section',
                    'deel_hr__direct_employee__creation__review_and_finish_section',
                    'deel_hr__direct_employee__creation__terms_section',
                    'deel_hr__direct_employee__onboarding__address',
                    'deel_hr__direct_employee__onboarding__employee_homepage',
                    'deel_hr__direct_employee__onboarding__onboarding_checklist_additional_details',
                    'deel_hr__direct_employee__onboarding__onboarding_checklist_bank_details',
                    'deel_hr__direct_employee__onboarding__onboarding_checklist_completion_modal',
                    'deel_hr__direct_employee__onboarding__password_creation',
                    'deel_hr__direct_employee__onboarding__personal_details',
                    'deel_hr__feedback/request',
                    'deel_hr__people__profile__benefits',
                    'deel_hr__people__profile__contracts',
                    'deel_hr__people__profile__coworking',
                    'deel_hr__people__profile__direct_manager_and_direct_reports',
                    'deel_hr__people__profile__documents',
                    'deel_hr__people__profile__employment_information_and_location',
                    'deel_hr__people__profile__equipment',
                    'deel_hr__people__profile__payments_and_expenses',
                    'deel_hr__people__profile__personal_information',
                    'deel_hr__people__profile__stock_options',
                    'deel_hr__people__profile__time_off',
                    'deel_hr__people__profile__profile_edits__contract_details',
                    'deel_hr__people__profile__profile_edits__direct_manager',
                    'deel_hr__people__profile__profile_edits__direct_reports',
                    'deel_hr__people__profile__profile_edits__employment_information',
                    'deel_hr__people__profile__profile_edits__location',
                    'deel_hr__people__profile__profile_edits__personal_information'
                )
                --or ticket.custom_domain = 'deel_hr_core_domain'
                then 'Deel HR Core'
            when
                ticket_his.value in (
                    'deel_hr__deel_engage__pto',
                    'hris__deel_engage',
                    'deel_hr__deel_engage__general_hris_questions_or_issues'
                )
                --or ticket.custom_domain = 'deel_engage_domain'
                then 'Deel Engage'
            when
                ticket_his.value in (
                    'deel_time_off__parental/maternal_leaves',
                    'deel_time_off__pto',
                    'deel_time_off__public_holidays',
                    'deel_time_off__public_sick_leaves'
                )
                --or ticket.custom_domain = 'deel_time_off'
                then 'Deel Time Off'
            when
                ticket_his.value in (
                    'account__verifications__client_edd_verification',
                    'account__verifications__kyc__details_on_existing_manual_verification_request',
                    'account__verifications__kyc__expired_docs',
                    'account__verifications__kyc__rejection_reason',
                    'account__verifications__kyc__technical_issues',
                    'account__verifications__background_check__certn_application_flow',
                    'account__verifications__background_check__request'
                )
                --or ticket.custom_domain in ('verification_domain', 'verifications_domain')
                then 'Verification'
            when
                ticket_his.value in (
                    'eor__managing_existing_contract__payroll__payroll_adjustment__product_guidance__change_existing_adjustment_items',
                    'eor__managing_existing_contract__payroll__payroll_adjustment__product_guidance__how_to_submit',
                    'eor__managing_existing_contract__payroll__payroll_adjustment__product_guidance__item_type_clarification_and_assistance',
                    'eor__managing_existing_contract__payroll__payroll_adjustment__status_submitted_items',
                    'eor__managing_existing_contract__payroll__confirmation_of_cutoff_and_payout_dates',
                    'eor__managing_existing_contract__payroll__payroll_adjustment__grossup_request',
                    'eor__managing_existing_contract__payroll_taxes__tax_breakdown__allowances_and_bonuses',
                    'eor__managing_existing_contract__payroll_taxes__tax_breakdown__expenses'
                )
                --or ticket.custom_domain = 'payroll_adjustments_domain'
                then 'Payroll Adjustments'
            when
                ticket_his.value in (
                    'contractor_contracts__sorted_contractor_experience__contractor_external_invoice_generator',
                    'contractor_contracts__sorted_contractor_experience__expenses_for_contractors',
                    'contractor_contracts__sorted_contractor_experience__tax_advice_marketplace',
                    'contractor_contracts__sorted_contractor_experience__tax_registration_freelancer'
                )
                --or ticket.custom_domain = 'contractor_experience_domain'
                then 'Contractor Experience'
            when
                ticket_his.value = 'eor__managing_existing_contract__additional_services_and_extra__time_tracking'
                --or ticket.custom_domain = 'time_tracking_domain'
                then 'Time Tracking'
            when
                ticket.custom_domain in (
                    'payroll_calculations_domain',
                    'payroll_calulations_domain'
                )
                then 'Payroll Calculations'
        end,
        ticket.domain_label
    ) as root_cause_domain_mapping,
    -------------------
    iff(
        ticket.custom_product_team is null and ticket.created_at::date < '2023-10-06',
        case
            when
                root_cause_domain_mapping = 'API'
                --or ticket.custom_product_team = 'api_product_team'
                then 'API'
            when
                root_cause_domain_mapping in (
                    'Contracts - Core',
                    'Contracts Invoices',
                    'Contracts - Shield'
                )
                --or ticket.custom_product_team = 'contracts_core_product_team'
                then 'Contracts Core'
            when
                root_cause_domain_mapping in (
                    'Deel Advance',
                    'Deel Card'
                )
                --or ticket.custom_product_team = 'deel_card___advance_product_team'
                then 'Deel Card & Advance'
            when
                root_cause_domain_mapping = 'EOR Amendements'
                --or ticket.custom_product_team = 'eor_contract_management____compliance_product_team'
                then 'EOR Contract Management & Compliance'
            when
                root_cause_domain_mapping = 'Benefits'
                --or ticket.custom_product_team = 'eor_benefits_product_team'
                then 'EOR Benefits & Scale'
            when
                root_cause_domain_mapping = 'Contracts - Extra'
                --or ticket.custom_product_team = 'extra_product_team'
                then 'Extra'
            when
                root_cause_domain_mapping = 'Global Payroll'
                --or ticket.custom_product_team = 'global_payroll_product_team'
                then 'Global Payroll'
            when
                root_cause_domain_mapping = 'Growth'
                --or ticket.custom_product_team = 'growth_product_team'
                then 'Growth'
            when root_cause_domain_mapping = 'HRIS Automation'
                then 'HRIS Automation'
            when root_cause_domain_mapping = 'HRIS Core'
                then 'HRIS Core'
            when
                root_cause_domain_mapping = 'Integrations'
                --or ticket.custom_product_team = 'integrations_product_team'
                then 'Integrations'
            when
                root_cause_domain_mapping = 'EOR Mobility'
                --or ticket.custom_product_team = 'mobility_product_team'
                then 'Mobility'
            when
                root_cause_domain_mapping in (
                    'Account Onboarding',
                    'Log-in & Email'
                )
                --and ticket.custom_product_team is null
                --or ticket.custom_product_team = 'onboarding_product_team'
                then 'Onboarding'
            -- when
            --     ticket.custom_product_team = 'onboarding_product_team'
            --     then 'Onboarding'
            -- when
            --     ticket.custom_product_team = 'documents_product_team'
            --    then 'Documents'
            when
                root_cause_domain_mapping = 'Client Invoices'
                --or ticket.custom_product_team = 'pay-ins_product_team'
                then 'Pay-ins'
            when
                root_cause_domain_mapping in (
                    'Early Withdrawals',
                    'EOR Payout',
                    'Withdrawals'
                )
                --or ticket.custom_product_team = 'pay-outs_product_team'
                then 'Pay-outs'
            when
                root_cause_domain_mapping in (
                    'Payroll Invoices',
                    'Payroll Payouts',
                    'Payroll Payslips',
                    'Payroll Taxes',
                    'Payroll Calculations'
                )
                --or ticket.custom_product_team = 'payroll_product_team'
                then 'Payroll'
            when
                root_cause_domain_mapping in (
                    'Organization Management',
                    'Platform'
                )
                --or ticket.custom_product_team = 'platform_product_team'
                then 'Platform'
            when
                root_cause_domain_mapping = 'Deel HR Automation'
                --or ticket.custom_product_team = 'deel_hr_automation_product_team'
                then 'Deel HR Automation'
            when
                root_cause_domain_mapping = 'Deel HR Core'
                --or ticket.custom_product_team = 'deel_hr_core_product_team'
                then 'Deel HR Core'
            when
                root_cause_domain_mapping = 'Deel Engage'
                --or ticket.custom_product_team = 'deel_hr_plugins_product_team'
                then 'Deel HR Plugins'
            when
                root_cause_domain_mapping = 'Deel Time Off'
                --or ticket.custom_product_team = 'deel_time_off_product_team'
                then 'Deel Time Off'
            when
                root_cause_domain_mapping = 'Verification'
                --or ticket.custom_product_team = 'verification_product_team'
                then 'Verification'
            when
                root_cause_domain_mapping = 'Contractor Experience'
                --or ticket.custom_product_team = 'contractor_experience_product_team'
                then 'Contractor Experience'
            when
                root_cause_domain_mapping = 'Time Tracking'
                --or ticket.custom_product_team = 'time_tracking_product_team'
                then 'Time Tracking'
            when
                root_cause_domain_mapping = 'EOR Onboarding'
                and ticket_his.value in (
                    'eor__before_the_setup__providing_ea_templates',
                    'eor__setup_stage__employee_onboarding__employee_agreement__qualified_electronic_signature',
                    'eor__setup_stage__initial_setup__employee_agreement_amendment_request__redlining_',
                    'eor__setup_stage__initial_setup__employee_agreement_clauses_clarification',
                    'eor__setup_stage__initial_setup__msa/sow_clarification'
                )
                then 'EOR Contract Management & Compliance'
            when
                root_cause_domain_mapping = 'EOR Onboarding'
                and ticket_his.value not in (
                    'eor__before_the_setup__providing_ea_templates',
                    'eor__setup_stage__employee_onboarding__employee_agreement__qualified_electronic_signature',
                    'eor__setup_stage__initial_setup__employee_agreement_amendment_request__redlining_',
                    'eor__setup_stage__initial_setup__employee_agreement_clauses_clarification',
                    'eor__setup_stage__initial_setup__msa/sow_clarification'
                )
                or ticket.custom_product_team = 'eor_onboarding_product_team'
                then 'EOR Onboarding'
            when
                root_cause_domain_mapping = 'Payroll Adjustments'
                and ticket_his.value not in (
                    'eor__managing_existing_contract__payroll__payroll_adjustment__grossup_request',
                    'eor__managing_existing_contract__payroll_taxes__tax_breakdown__allowances_and_bonuses',
                    'eor__managing_existing_contract__payroll_taxes__tax_breakdown__expenses'
                )
                then 'EOR Active Contract'
            when
                root_cause_domain_mapping = 'Payroll Adjustments'
                and ticket_his.value in (
                    'eor__managing_existing_contract__payroll__payroll_adjustment__grossup_request',
                    'eor__managing_existing_contract__payroll_taxes__tax_breakdown__allowances_and_bonuses',
                    'eor__managing_existing_contract__payroll_taxes__tax_breakdown__expenses'
                )
                then 'Payroll'
            when
                root_cause_domain_mapping = 'EOR Active contracts & Terminations'
                and ticket_his.value in (
                    'eor__managing_existing_contract__additional_services_and_extra__reports',
                    'eor__managing_existing_contract__payslip__item_salary_calculation_pro_rated'
                )
                --or ticket.custom_product_team = 'eor_active_contract_product_team'
                then 'EOR Active Contract'
            when
                root_cause_domain_mapping = 'EOR Active contracts & Terminations'
                and ticket_his.value not in (
                    'eor__managing_existing_contract__additional_services_and_extra__reports',
                    'eor__managing_existing_contract__payslip__item_salary_calculation_pro_rated'
                )
                --or ticket.custom_product_team = 'eor_terminations_and_fees_product_team'
                then 'EOR Terminations and Fees'
            when
                root_cause_domain_mapping in (
                    'Other',
                    'Customer Success'
                )
                and ticket_his.value not in (
                    'account__log_in__system_downtime',
                    'roots__set_up',
                    'roots__syncing_issues'
                )
                --or ticket.custom_product_team = 'other_product_team'
                then 'Other'
            when
                root_cause_domain_mapping = 'Other'
                and ticket_his.value = 'account__log_in__system_downtime'
                --or ticket.custom_product_team = 'infrastructure_product_team'
                then 'Infrastructure'
            when
                root_cause_domain_mapping = 'Other'
                and ticket_his.value in (
                    'roots__set_up',
                    'roots__syncing_issues'
                )
                then 'Roots'
        end,
        -------------------
        ticket.product_team_label
    ) as domain_product_team_mapping,
    -------------------
    case
        when ticket_his.value = 'eor__managing_existing_contract__payroll__missing_items_in_payroll__missing_13th/14th_salary'
            then '13th/14th Paycheck'
        when
            ticket_his.value in (
                'payments__deel_advance__cancellation_request',
                'payments__deel_advance__eligibility_issues/questions',
                'payments__deel_advance__limits',
                'payments__deel_advance__repayment_issues',
                'payments__deel_advance__request_status_/_rejection_reason',
                'payments__early_withdrawal__eligibility_issues',
                'payments__early_withdrawal__fees_or_fx',
                'payments__early_withdrawal__withdrawal_issue'
            )
            then 'Advance and Early Withdrawal'
        when
            ticket_his.value in (
                'deel_shield__amendment_questions',
                'eor__managing_existing_contract__amendments__cancel_amendment',
                'eor__managing_existing_contract__amendments__initate_amendment_request',
                'eor__managing_existing_contract__amendments__off-platform_amendments',
                'eor__managing_existing_contract__amendments__start_date_amendment',
                'eor__managing_existing_contract__amendments__status_of_amendment'
            )
            then 'Amendments'
        when ticket_his.value in (
            'eor__managing_existing_contract__health_benefits__enrollment_questions',
            'eor__managing_existing_contract__health_benefits_and_pension__health_benefits__coverage_questions',
            'eor__managing_existing_contract__health_benefits_and_pension__health_benefits__opt-out_request',
            'eor__managing_existing_contract__health_benefits_and_pension__health_benefits__payout__contribution_changes',
            'eor__managing_existing_contract__health_benefits_and_pension__health_benefits__payout__incorrect_payment_amount',
            'eor__managing_existing_contract__health_benefits_and_pension__health_benefits__plan_change',
            'eor__managing_existing_contract__health_benefits_and_pension__pension__contribution_changes',
            'eor__managing_existing_contract__health_benefits_and_pension__pension__coverage_questions',
            'eor__managing_existing_contract__health_benefits_and_pension__pension__opt-out_request',
            'eor__managing_existing_contract__payroll_taxes__tax_breakdown__benefits',
            'eor__managing_existing_contract__pension__enrollment_questions',
            'peo_client_question_benefits',
            'peo_employee_question_benefits'
        ) then 'Benefits'
        when ticket_his.value in (
            'payments__deel_card__card_delivery',
            'payments__deel_card__card_replacement/card_cancellation',
            'payments__deel_card__general_information__card_restrictions__limits',
            'payments__deel_card__general_information__card_restrictions__unsupported_merchants',
            'payments__deel_card__general_information__eligibility_issues/questions',
            'payments__deel_card__general_information__how_to_fund_or_withdraw_balance_from_card',
            'payments__deel_card__general_information__other_general_information',
            'payments__deel_card__transactions__disputes',
            'payments__deel_card__transactions__refunds',
            'payments__deel_card__transactions__transaction_issues',
            'payments__deel_card__transactions__transaction_report_request',
            'payments__deel_card__verification__information_update',
            'payments__deel_card__verification__verification_issues'
        ) then 'Cards, Cards fulfillment'
        when
            ticket_his.value in (
                'contractor_contracts__managing__amendments__contractor_initiated',
                'contractor_contracts__managing__amendments__field_payments',
                'contractor_contracts__managing__amendments__mass_amendments',
                'contractor_contracts__managing__extras_and_other__commission_agents',
                'contractor_contracts__managing__extras_and_other__equipment_agreements',
                'contractor_contracts__managing__extras_and_other__feedback/request',
                'contractor_contracts__managing__invoices__invoice_actions__add_information_on_invoice',
                'contractor_contracts__managing__invoices__invoice_actions__cancelling/reinstating_invoices',
                'contractor_contracts__managing__invoices__invoice_actions__cancelling/reinstating_invoices',
                'contractor_contracts__managing__invoices__invoice_actions__custom_invoice_upload',
                'contractor_contracts__managing__invoices__invoice_actions__payment_approvals',
                'contractor_contracts__managing__invoices__invoice_adjustment__add/delete/edit_items',
                'contractor_contracts__managing__invoices__invoice_adjustment__approval',
                'contractor_contracts__managing__invoices__invoice_adjustment__mass_adjustments',
                'contractor_contracts__managing__invoices__invoice_adjustment__VAT',
                'contractor_contracts__managing__invoices__mismatch_information_on_invoice',
                'contractor_contracts__managing__invoices__one-off_payments',
                'contractor_contracts__managing__payment_due_date_not_clear',
                'contractor_contracts__managing__terminating_/_reinstating_contracts',
                'contractor_contracts__managing__work_submission__approval',
                'contractor_contracts__managing__work_submission__cutoff',
                'contractor_contracts__managing__work_submission__submit/edit/delete_work_submission',
                'contractor_contracts__NDA__contractor_signing_issue',
                'contractor_contracts__NDA__general_question',
                'contractor_contracts__setup__feedback/request',
                'contractor_contracts__setup__filling_the_tax_forms',
                'contractor_contracts__setup__signing_a_contract',
                'contractor_contracts__setup__signing_a_contract_email_mismatch',
                'contractor_contracts__setup__which_type_questioning'
            )
            then 'Contractor General'
        when ticket_his.value in (
            'customer_success__churn_risk',
            'customer_success__expansion_request',
            'customer_success__meeting_follow_up',
            'customer_success__meeting_request',
            'customer_success__onboarding__check_in',
            'customer_success__onboarding__country_specific_query',
            'customer_success__onboarding__handoff',
            'customer_success__onboarding__payments_query',
            'customer_success__onboarding__scheduling_meeting'
        ) then 'Customer success'
        when
            ticket_his.value in (
                'account__contractor_setup__compliance_documents__assistance_to_fill_out_document',
                'account__contractor_setup__compliance_documents__platform_assistance_or_tech_issues',
                'account__contractor_setup__compliance_documents__requirement_necessity_or_unable_to_provide',
                'deel_hr__direct_employee__onboarding__onboarding_checklist_additional_details',
                'deel_hr__people__profile__documents',
                'deel_hr__people__profile__personal_information',
                'deel_hr__people__profile__profile_edits__location',
                'deel_hr__people__profile__profile_edits__personal_information',
                'eor__before_the_setup__general_country_information__employee_onboarding_requirements',
                'eor__managing_existing_contract__payslip__incorrect_employee_details',
                'eor__setup_stage__employee_onboarding__onboarding_compliance_documents__clarifications_or_enquiries',
                'eor__setup_stage__employee_onboarding__onboarding_compliance_documents__options_expired/non-available_doc',
                'eor__setup_stage__employee_onboarding__onboarding_compliance_documents__product_assistance_or_tech_issues',
                'eor__setup_stage__employee_onboarding__onboarding_compliance_documents__status_or_rejection_reason',
                'eor__setup_stage__employee_signup_to_deel__personal_information_changes'
            )
            then 'Employee Data and Compliance Document Management'
        when
            ticket_his.value in (
                'account__onboarding__mass_onboarding__hris_flow',
                'account__onboarding__onboarding_tracker_issues',
                'deel_hr__direct_employee__creation__create_profile_and_invite_section',
                'deel_hr__direct_employee__creation__employee_section',
                'deel_hr__direct_employee__creation__employment_agreement_section',
                'deel_hr__direct_employee__creation__ob_section',
                'deel_hr__direct_employee__creation__review_and_finish_section',
                'deel_hr__direct_employee__creation__terms_section',
                'deel_hr__direct_employee__onboarding__address',
                'deel_hr__direct_employee__onboarding__employee_homepage',
                'deel_hr__direct_employee__onboarding__onboarding_checklist_bank_details',
                'deel_hr__direct_employee__onboarding__onboarding_checklist_completion_modal',
                'deel_hr__direct_employee__onboarding__password_creation',
                'deel_hr__direct_employee__onboarding__personal_details',
                'deel_shield__onboarding',
                'eor__before_the_setup__eor_country_availability',
                'eor__before_the_setup__general_country_information__employee_visa_requirements',
                'eor__before_the_setup__general_country_information__hiring_cost_details_and_payment_requirements',
                'eor__before_the_setup__general_country_information__hiring_requirements_and_contract_terms',
                'eor__before_the_setup__providing_ea_templates',
                'eor__setup_stage__employee_onboarding__employee_agreement__agreement_not_sent',
                'eor__setup_stage__employee_onboarding__employee_agreement__agreement_sent_but_not_countersigned',
                'eor__setup_stage__employee_onboarding__employee_agreement__agreement_with_incorrect_details',
                'eor__setup_stage__employee_onboarding__employee_agreement__qualified_electronic_signature',
                'eor__setup_stage__employee_onboarding__employment_letter_requests',
                'eor__setup_stage__employee_onboarding__onboarding_assistance_to_fill_out_form_on_employee_app',
                'eor__setup_stage__employee_signup_to_deel__access_to_employee_app',
                'eor__setup_stage__employee_signup_to_deel__welcome_email',
                'eor__setup_stage__initial_setup__employee_agreement_clauses_clarification'
            )
            then 'Employee Onboarding Experience'
        when
            ticket_his.value in (
                'eor__managing_existing_contract__additional_services_and_extra__reports',
                'eor__managing_existing_contract__payroll__confirmation_of_cutoff_and_payout_dates',
                'eor__setup_stage__initial_setup__msa/sow_clarification',
                'eor__setup_stage__initial_setup__setting_up_fte_contract_overview',
                'eor__setup_stage__quote__adjusting_management_fee',
                'eor__setup_stage__quote__deposit_-_common_questions/issues',
                'eor__setup_stage__quote__quote_items_clarification',
                'global_payroll__client_question__country_availability',
                'global_payroll__client_question__country_specific_compliance',
                'global_payroll__client_question__other',
                'global_payroll__client_question__payments'
            )
            then 'EOR General'
        when ticket_his.value = 'eor__setup_stage__initial_setup__contracts_with_foreign_currency'
            then 'EOR Payments in Foreign Currency'
        when ticket_his.value = 'eor__setup_stage__initial_setup__employee_agreement_amendment_request__redlining_'
            then 'EOR Redlines'
        when ticket_his.value = 'deel_hr__people__profile__stock_options'
            then 'Equity'
        when
            ticket_his.value in (
                'api_and_integrations__integrations__expense_management',
                'eor__managing_existing_contract__payroll__item_clarification__expenses_allowances_bonuses',
                'eor__managing_existing_contract__payroll__missing_items_in_payroll__missing_expense',
                'eor__managing_existing_contract__payroll__payroll_adjustment__grossup_request',
                'eor__managing_existing_contract__payroll__payroll_adjustment__product_guidance__change_existing_adjustment_items',
                'eor__managing_existing_contract__payroll__payroll_adjustment__product_guidance__how_to_submit',
                'eor__managing_existing_contract__payroll__payroll_adjustment__product_guidance__item_type_clarification_and_assistance',
                'eor__managing_existing_contract__payroll__payroll_adjustment__status_submitted_items',
                'eor__managing_existing_contract__payroll_taxes__tax_breakdown__allowances_and_bonuses',
                'eor__managing_existing_contract__payroll_taxes__tax_breakdown__expenses',
                'global_payroll__expense_submission',
                'peo__expense_submission'
            )
            then 'Expenses & Adjustments'
        when
            ticket_his.value in (
                'api_and_integrations__integrations__expense_management',
                'eor__managing_existing_contract__payroll__item_clarification__expenses_allowances_bonuses',
                'eor__managing_existing_contract__payroll__missing_items_in_payroll__missing_expense',
                'eor__managing_existing_contract__payroll__payroll_adjustment__grossup_request',
                'eor__managing_existing_contract__payroll__payroll_adjustment__product_guidance__change_existing_adjustment_items',
                'eor__managing_existing_contract__payroll__payroll_adjustment__product_guidance__how_to_submit',
                'eor__managing_existing_contract__payroll__payroll_adjustment__product_guidance__item_type_clarification_and_assistance',
                'eor__managing_existing_contract__payroll__payroll_adjustment__status_submitted_items',
                'eor__managing_existing_contract__payroll_taxes__tax_breakdown__allowances_and_bonuses',
                'eor__managing_existing_contract__payroll_taxes__tax_breakdown__expenses',
                'global_payroll__expense_submission',
                'peo__expense_submission'
            )
            then 'Expenses & Adjustments'
        when ticket_his.value in (
            'global_payroll__employee_question__details_update',
            'global_payroll__employee_question__payslip__salary_calculation'
        ) then 'GP General'
        when ticket_his.value in (
            'global_payroll__client_question__payroll',
            'peo__client_question__payroll'
        ) then 'GP Payroll Process Client Interactions'
        when
            ticket_his.value in (
                'product_general__extra__hofy__equipment_questions',
                'product_general__extra__hofy__hofy_support'
            )
            then 'Hofy'
        when
            ticket_his.value in (
                'deel_hr__deel_engage__1on1s',
                'deel_hr__deel_engage__announcements',
                'deel_hr__deel_engage__connections',
                'deel_hr__deel_engage__general_hris_questions_or_issues',
                'deel_hr__deel_engage__onboarding',
                'deel_hr__deel_engage__org_chart',
                'deel_hr__deel_engage__pulse_surveys',
                'deel_hr__deel_engage__referrals',
                'deel_hr__employee_app__coworker_profile_page',
                'deel_hr__employee_app__home_page',
                'deel_hr__employee_app__profile_page',
                'deel_hr__employee_app__public_people_list',
                'deel_hr__employee_app__search_and_filters',
                'deel_hr__general__feedback/request',
                'deel_hr__general__fees_and_invoices',
                'deel_hr__general__reports',
                'deel_hr__people__list__hiring_types',
                'deel_hr__people__list__payments',
                'deel_hr__people__list__people_summary_report',
                'deel_hr__people__list__search_and_filters',
                'deel_hr__people__list__statuses',
                'deel_hr__people__profile__benefits',
                'deel_hr__people__profile__contracts',
                'deel_hr__people__profile__coworking',
                'deel_hr__people__profile__direct_manager_and_direct_reports',
                'deel_hr__people__profile__employment_information_and_location',
                'deel_hr__people__profile__equipment',
                'deel_hr__people__profile__payments_and_expenses',
                'deel_hr__people__profile__profile_edits__contract_details',
                'deel_hr__people__profile__profile_edits__direct_manager',
                'deel_hr__people__profile__profile_edits__direct_reports',
                'deel_hr__people__profile__profile_edits__employment_information'
            )
            then 'HRIS General'
        when
            ticket_his.value in (
                'eor__managing_existing_contract__eor_invoices__invoice_general_questions_or_issues',
                'eor__managing_existing_contract__eor_invoices__management_fee_and_other_fees'
            )
            then 'Invoicing'
        when ticket_his.value = 'eor__setup_stage__employee_onboarding__medical_checks'
            then 'Medical Exams'
        when
            ticket_his.value in (
                'eor__employee_visa__uploading_visa_or_proof_of_work_documents',
                'eor__employee_visa__visa_invoicing',
                'eor__employee_visa__visa_sponsorship_request_status',
                'eor__employee_visa__visa_support__business_travel',
                'eor__employee_visa__visa_support__general_eligibility',
                'eor__employee_visa__visa_support__personal_travel_or_vacation',
                'eor__employee_visa__visa_support__visa_denied',
                'eor__employee_visa__visa_termination'
            )
            then 'Mobility'
        when
            ticket_his.value in (
                'account__client_setup__changing_personal/company_details',
                'account__client_setup__setting_permissions_for_team_members',
                'account__client_setup__setting_up_teams',
                'account__contractor_setup__changing_account_type',
                'account__contractor_setup__changing_personal_details',
                'account__contractor_setup__signup_before_invite',
                'account__general__delete_account',
                'account__general__email_change',
                'account__general__email_verification',
                'account__log_in__2fa_reset',
                'account__log_in__other',
                'account__log_in__password_reset_issues',
                'account__log_in__system_downtime',
                'account__verifications__background_check__certn_application_flow',
                'account__verifications__background_check__request',
                'account__verifications__client_edd_verification',
                'account__verifications__kyc__details_on_existing_manual_verification_request',
                'account__verifications__kyc__expired_docs',
                'account__verifications__kyc__rejection_reason',
                'account__verifications__kyc__technical_issues',
                'api_and_integrations__deel_api__requests_api_deel',
                'api_and_integrations__deel_api__requests_api_partners',
                'api_and_integrations__integrations__ats',
                'api_and_integrations__integrations__netsuite',
                'api_and_integrations__integrations__quickbooks',
                'api_and_integrations__integrations__sso',
                'api_and_integrations__integrations__user_management',
                'api_and_integrations__integrations__xero',
                'other__duplicate_conversation__duplicate_conversation',
                'other__internal_email',
                'other__random/spam__random/spam',
                'other__soc2_and_soc3_request',
                'other__user_is_non-responsive_from_the_initial_message',
                'other__user_s_issue_or_question_is_unclear',
                'product_general__extra__insurance',
                'product_general__extra__perks__code_not_working',
                'product_general__extra__perks__other',
                'product_general__general_info__demo_call__scheduling_a_demo_call_-_apac',
                'product_general__general_info__demo_call__scheduling_a_demo_call_-_emea',
                'product_general__general_info__demo_call__scheduling_a_demo_call_-_nam_/_latam',
                'product_general__general_info__general',
                'product_general__general_info__notifications__feedback/request',
                'product_general__general_info__notifications__general_info/changes_to_notification_settings',
                'product_general__general_info__service_fees_inquiry',
                'product_general__global_hiring_toolkit',
                'product_general__partnership_offerrings',
                'product_general__referrals'
            )
            then 'Non-Program - Miscellaneous'
        when
            ticket_his.value in (
                'customer_success__termination_status',
                'deel_hr__offboarding_flow__final_paycheck',
                'deel_hr__offboarding_flow__offboarding_timeline',
                'deel_hr__offboarding_flow__responsibility_transfer',
                'deel_hr__offboarding_flow__review_and_finish',
                'deel_hr__offboarding_flow__termination_details',
                'deel_hr__offboarding_flow__work_email',
                'deel_shield__terminations',
                'eor__managing_existing_contract__terminations_and_resignations__deposit_refund',
                'eor__managing_existing_contract__terminations_and_resignations__final_payout__incorrect_prorata_salary_calculation',
                'eor__managing_existing_contract__terminations_and_resignations__final_payout__severance_payout',
                'eor__managing_existing_contract__terminations_and_resignations__final_payout__vacation_accrual_payout',
                'eor__managing_existing_contract__terminations_and_resignations__resignations__initiating_a_resignation_request',
                'eor__managing_existing_contract__terminations_and_resignations__resignations__requesting_a_resignation_related_document',
                'eor__managing_existing_contract__terminations_and_resignations__resignations__tracking_resignation_status',
                'eor__managing_existing_contract__terminations_and_resignations__terminations__initiating_a_termination_request',
                'eor__managing_existing_contract__terminations_and_resignations__terminations__requesting_a_termination_related_document',
                'eor__managing_existing_contract__terminations_and_resignations__terminations__tracking_termination_status'
            )
            then 'Offboarding Experience'
        when ticket_his.value = 'eor__managing_existing_contract__payroll__one-off_or_on_demand_payment_request'
            then 'On-demand Payroll'
        when
            ticket_his.value in (
                'payments__client_payments__cancellations_and_refunds__payment_cancellation_request',
                'payments__client_payments__cancellations_and_refunds__refunds',
                'payments__client_payments__contractor_invoice_availability_setup',
                'payments__client_payments__failed_payment_/_payment_issue__direct_debit',
                'payments__client_payments__failed_payment_/_payment_transfer_issue__bank_transfer',
                'payments__client_payments__failed_payment_/_payment_transfer_issue__brex',
                'payments__client_payments__failed_payment_/_payment_transfer_issue__coinbase',
                'payments__client_payments__failed_payment_/_payment_transfer_issue__credit/debit_card',
                'payments__client_payments__failed_payment_/_payment_transfer_issue__direct_debit',
                'payments__client_payments__failed_payment_/_payment_transfer_issue__mercury',
                'payments__client_payments__failed_payment_/_payment_transfer_issue__wise',
                'payments__client_payments__general_payment_questions/issues__bank_details_information',
                'payments__client_payments__general_payment_questions/issues__early_invoice_release_request',
                'payments__client_payments__general_payment_questions/issues__emails/notifications_issues',
                'payments__client_payments__general_payment_questions/issues__estimate_for_payment_to_be_on_balance__before_payday',
                'payments__client_payments__general_payment_questions/issues__estimate_for_payment_to_be_on_balance__client_paid_late',
                'payments__client_payments__general_payment_questions/issues__eta_for_payment_to_reach_deel',
                'payments__client_payments__other_payment_issue__auto-payment',
                'payments__client_payments__other_payment_issue__deel_reference',
                'payments__client_payments__other_payment_issue__duplicate_payment',
                'payments__client_payments__other_payment_issue__overdue_payment',
                'payments__client_payments__other_payment_issue__overpayment/underpayment',
                'payments__client_payments__other_payment_issue__statements/receipts',
                'payments__client_payments__payment_amount_issues__billing_credits',
                'payments__client_payments__payment_amount_issues__client_balances',
                'payments__client_payments__payment_amount_issues__fees_or_fx',
                'payments__client_payments__payment_amount_issues__payment_amount_inquiry',
                'payments__client_payments__payment_amount_issues__payment_amount_inquiry',
                'payments__client_payments__setting_up_a_payment_method__bank_transfer',
                'payments__client_payments__setting_up_a_payment_method__brex',
                'payments__client_payments__setting_up_a_payment_method__coinbase',
                'payments__client_payments__setting_up_a_payment_method__credit/debit_card',
                'payments__client_payments__setting_up_a_payment_method__direct_debit',
                'payments__client_payments__setting_up_a_payment_method__mercury',
                'payments__client_payments__setting_up_a_payment_method__wise'
            )
            then 'Payins (pull methods)'
        when
            ticket_his.value in (
                'eor__managing_existing_contract_payroll_cutoff_and_payout_date_confirmation_of_date',
                'payments__employee_payroll__missing_salary_payment',
                'peo__client_question__payments'
            )
            then 'Payments Tooling & Upload'
        when
            ticket_his.value in (
                'payments__contractor_withdrawals__document_request__firc/noc',
                'payments__contractor_withdrawals__document_request__mt103',
                'payments__contractor_withdrawals__document_request__other',
                'payments__contractor_withdrawals__fees_or_rates_questions/issues',
                'payments__contractor_withdrawals__general__adding_withdrawal_reference/description',
                'payments__contractor_withdrawals__general__auto-withdrawal_issues',
                'payments__contractor_withdrawals__general__balance_to_be_withdrawn_after_30days',
                'payments__contractor_withdrawals__general__incident/outage',
                'payments__contractor_withdrawals__general__supported_methods_country_currency_banks',
                'payments__contractor_withdrawals__general__withdrawal_flow/how-to_withdraw',
                'payments__contractor_withdrawals__general__withdrawals_to_third_party_account',
                'payments__contractor_withdrawals__setting_up_a_withdrawal__bank_transfer',
                'payments__contractor_withdrawals__setting_up_a_withdrawal__binance',
                'payments__contractor_withdrawals__setting_up_a_withdrawal__coinbase',
                'payments__contractor_withdrawals__setting_up_a_withdrawal__general_info',
                'payments__contractor_withdrawals__setting_up_a_withdrawal__payoneer',
                'payments__contractor_withdrawals__setting_up_a_withdrawal__paypal',
                'payments__contractor_withdrawals__setting_up_a_withdrawal__paysend',
                'payments__contractor_withdrawals__setting_up_a_withdrawal__revolut',
                'payments__contractor_withdrawals__setting_up_a_withdrawal__wise',
                'payments__contractor_withdrawals__withdrawal_cancellation',
                'payments__contractor_withdrawals__withdrawal_eta__binance',
                'payments__contractor_withdrawals__withdrawal_eta__coinbase',
                'payments__contractor_withdrawals__withdrawal_eta__dlocal',
                'payments__contractor_withdrawals__withdrawal_eta__general_info',
                'payments__contractor_withdrawals__withdrawal_eta__jpm',
                'payments__contractor_withdrawals__withdrawal_eta__payoneer',
                'payments__contractor_withdrawals__withdrawal_eta__paypal',
                'payments__contractor_withdrawals__withdrawal_eta__paysend',
                'payments__contractor_withdrawals__withdrawal_eta__revolut',
                'payments__contractor_withdrawals__withdrawal_eta__wise',
                'payments__contractor_withdrawals__withdrawal_issue__binance',
                'payments__contractor_withdrawals__withdrawal_issue__coinbase',
                'payments__contractor_withdrawals__withdrawal_issue__dlocal',
                'payments__contractor_withdrawals__withdrawal_issue__general_info',
                'payments__contractor_withdrawals__withdrawal_issue__jpm',
                'payments__contractor_withdrawals__withdrawal_issue__payoneer',
                'payments__contractor_withdrawals__withdrawal_issue__paypal',
                'payments__contractor_withdrawals__withdrawal_issue__paysend',
                'payments__contractor_withdrawals__withdrawal_issue__revolut',
                'payments__contractor_withdrawals__withdrawal_issue__wise'
            )
            then 'Payouts for Contractors'
        when
            ticket_his.value in (
                'eor__managing_existing_contract__payroll__mismatch_salary_payout_and_payslip',
                'eor__managing_existing_contract__payroll__payroll_taxes__employee_tax_document__tax_declarations',
                'eor__managing_existing_contract__payroll__payroll_taxes__employee_tax_document__year_end_tax_documents',
                'eor__managing_existing_contract__payslip__payslip_missing_from_employee',
                'eor__managing_existing_contract__payslip__unknown_deductions',
                'global_payroll__employee_question__payslip__other',
                'peo__employee_question__payslip__other'
            )
            then 'Payroll Customer Deliverables'
        when
            ticket_his.value in (
                'eor__managing_existing_contract__payroll__item_clarification__benefits',
                'eor__managing_existing_contract__payroll__item_clarification__employer_cost',
                'eor__managing_existing_contract__payroll__item_clarification__others',
                'eor__managing_existing_contract__payroll__item_clarification__salary',
                'eor__managing_existing_contract__payroll__item_clarification__taxation',
                'eor__managing_existing_contract__payroll__payroll_taxes__general_country_taxation_question',
                'eor__managing_existing_contract__payroll_taxes__tax_breakdown__salary',
                'eor__managing_existing_contract__payslip__item_salary_calculation_pro_rated',
                'product_general__taxes'
            )
            then 'Payroll Support Management'
        when ticket_his.value = 'deel_shield__sign-up_question'
            then 'Shield'
        when
            ticket_his.value in (
                'contractor_contracts__sorted_contractor_experience__contractor_external_invoice_generator',
                'contractor_contracts__sorted_contractor_experience__expenses_for_contractors',
                'contractor_contracts__sorted_contractor_experience__sorted_general_questions',
                'contractor_contracts__sorted_contractor_experience__tax_advice_marketplace',
                'contractor_contracts__sorted_contractor_experience__tax_registration_freelancer'
            )
            then 'Sorted'
        when
            ticket_his.value in (
                'api_and_integrations__integrations__bamboohr',
                'api_and_integrations__integrations__hibob',
                'contractor_contracts__managing__extras_and_other__time_off_submission',
                'deel_hr__deel_engage__pto',
                'deel_hr__people__profile__time_off',
                'deel_time_off__parental/maternal_leaves',
                'deel_time_off__pto',
                'deel_time_off__public_holidays',
                'deel_time_off__public_sick_leaves'
            )
            then 'Time off'
        when
            ticket_his.value in (
                'eor__managing_existing_contract__additional_services_and_extra__time_tracking',
                'eor__managing_existing_contract__payroll__overtime_payment_request'
            )
            then 'Time Tracking'
        when
            ticket_his.value in (
                'peo__client_question__compliance',
                'peo__client_question__other',
                'peo__employee_question__details_update',
                'peo__employee_question__payslip__salary_calculation'
            )
            then 'US PEO'
        when ticket_his.value = 'product_general__extra__wework'
            then 'WeWork'
        else 'Not mapped'
    end as program_mapping

from
    {{ ref('stg_zendesk_support_deel__tickets_field_history') }} as ticket_his
    left join labels_mapping as ticket
        on ticket_his.ticket_id = ticket.ticket_id
where
    ticket_his.field_name = '360026775198'
    and ticket_his.value is not null
    and ticket_his.value != ''
qualify row_number() over (partition by ticket_his.ticket_id order by ticket_his.updated desc) = 1
