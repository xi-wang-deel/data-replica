{{ config(
    materialized = "table",
    schema = "cohere",
    tags = ["hourly"],
) }}

with chatbot_events as (
    select *
    from {{ ref('stg_heap_cohere_deel__chatbot_events') }}
),

events as (
    select
        _session_id as _session_id,
        listagg(distinct event_action, ',, ') within group (order by event_action) as session_events,
        listagg(distinct workflow_name, ',, ') within group (order by workflow_name) as distinct_workflow_name_events,
        listagg(workflow_name, ',, ') within group (order by created_at asc) as workflow_name_events,
        listagg(root_cause, ',, ') within group (order by created_at asc) as root_cause_events,
        listagg(iff(regexp_replace(workflow_name, '__', '**') ilike '%**%',regexp_replace(workflow_name, '__', '**'), null), ',, ') within group (order by created_at asc) as workflow_with_root_cause_name_events,
        listagg(agent_email, ',, ') within group (order by created_at asc) as agent_email_events,
        max(enduser_profile_type) as enduser_profile_type,
        max(_user_id) as _user_id

    from
         chatbot_events
    where channel = 'Chat'
    group by 1
),

aggregated_events as (
    select
        b._session_id,
        b.session_events,
        b.distinct_workflow_name_events,
        b.workflow_name_events,
        b.enduser_profile_type,
        b._user_id,
        iff(b.session_events ilike '%Handover%' or b.session_events ilike '%Survey%' or b.workflow_name_events ilike '%Contact Agent%', false, true) as is_deflected,
        iff(split_part(b.workflow_name_events, ',, ', -1) = '', null, split_part(b.workflow_name_events, ',, ', -1)) as workflow_name,
        iff(split_part(b.root_cause_events, ',, ', -1) = '', null, split_part(b.root_cause_events, ',, ', -1)) as root_cause,
        iff(split_part(b.workflow_with_root_cause_name_events, ',, ', -1) = '', null, split_part(b.workflow_with_root_cause_name_events, ',, ', -1)) as root_cause_in_workflow,
        iff(split_part(b.agent_email_events, ',, ', -1) = '', null, split_part(b.agent_email_events, ',, ', -1)) as agent_email,
        min(e.created_at) as created_at,
        min(e.zendesk_ticket_id) as zendesk_ticket_id

    from
        events as b
    left join chatbot_events as e
        on e._session_id = b._session_id
    group by 1, 2, 3, 4, 5, 6, 7 , 8, 9, 10, 11
    order by created_at desc
),

cte_to_include_deel_custom_logic_in_all_events as (
    select
        _session_id,
        session_events,
        enduser_profile_type,
        _user_id,
        is_deflected,
        workflow_name,
        replace(coalesce( root_cause, root_cause_in_workflow), '**', '__') as merged_root_cause,
        agent_email,
        created_at,
        zendesk_ticket_id,
        regexp_replace(workflow_name, '__', '**') as workflow_name_2,
        case
            when is_deflected = true and (workflow_name_2 in ('Positive review', 'SVB', 'Visit help center') or workflow_name_2 ilike '%**%') then 'Self-Served'
            when workflow_name_2 not ilike '%**%' and workflow_name_2 not in ('Greeting', 'Salutations', 'KB Lookup', 'Need detail', 'Unknown Question', 'Contact Agent', 'Phone Support', 'Positive review', 'SVB', 'Visit help center', 'Negative review', 'Empty', 'CSAT Test (CX)') then 'Neglected'
            when workflow_name_2 in ('Greeting', 'Salutations') then 'Not Started'
            when workflow_name_2 in ('KB Lookup', 'Need detail', 'Unknown Question') or (workflow_name_2 = 'Contact Agent' and merged_root_cause is null) then 'Unmatched'
            when (workflow_name_2 in ('Contact Agent', 'Phone Support') and merged_root_cause is not null or (workflow_name_2 = 'Negative review')) then 'Contact an Agent'
            when workflow_name_2 = 'Empty' then 'Empty'
            when workflow_name_2 = 'CSAT Test (CX)' then 'Test'
            else 'Undefined - Other'
        end as session_category
    from
        aggregated_events
),

filter_to_exclude_sessions_cohere_logic as (
    select
        _session_id,
        lead(created_at) over (partition by _user_id order by created_at asc) as following_user_session_created_at,
        lead(is_deflected) over (partition by _user_id order by created_at asc) as following_user_session_is_deflected,
        datediff('minute', created_at, following_user_session_created_at) as time_between_sessions,
        rank() over (partition by _user_id order by created_at asc) as rank,
        iff(time_between_sessions < 60 and following_user_session_is_deflected = false and is_deflected = true, false, true) as is_session_included
    from
        aggregated_events
    where distinct_workflow_name_events != 'Greeting'
),

root_cause_filtering as (
    select
        de._session_id,
        de.enduser_profile_type,
        de._user_id,
        iff(de.is_deflected = true and de.zendesk_ticket_id is null, true, false) as is_deflected,
        de.workflow_name,
        iff(regexp_replace(de.merged_root_cause, '__', '*') like '%*%', de.merged_root_cause, null) as final_root_cause,
        de.agent_email,
        de.created_at,
        de.zendesk_ticket_id,
        de.session_category,
        co.following_user_session_created_at,
        co.following_user_session_is_deflected,
        co.time_between_sessions,
        co.rank,
        coalesce( co.is_session_included, iff(lower(session_events) not like '%query%' and workflow_name = 'Greeting', false, true), true) as is_session_included,
        case                        ---https://docs.google.com/spreadsheets/d/1JAfYSdddMZu74Ao0Hoj4MmukZ2yV3e8WWYofvDoA0XQ/edit?pli=1#gid=1498861187   -- File has 643 rows
        when final_root_cause in ('integrations__api', 'api__issues_general') then 'API' -- #2 cases in Root Cause Revamp List
        when final_root_cause in ('contractor_contracts__managing__amendments', 'contractor_contracts__managing__commission_agents',
                           'contractor_contracts__managing__cycle_synchronization', 'contractor_contracts__managing__feedback/request',
                           'contractor_contracts__managing__invoice_adjustment', 'contractor_contracts__managing__one-off_payments',
                           'contractor_contracts__managing__other', 'contractor_contracts__managing__terminating_/_reinstating_contracts',
                           'contractor_contracts__managing__time_off_submission', 'contractor_contracts__managing__work_submission',
                           'contractor_contracts__setup__feedback/request', 'contractor_contracts__setup__general_information',
                           'contractor_contracts__setup__other', 'contractor_contracts__setup__signning_a_contract', 'contractor_contracts__setup__signing_a_contract',
                           'contractor_contracts__setup__which_type_questioning') then 'Contracts - Core' -- #15 in Root Cause Revamp List
        when final_root_cause in ('contractor_contracts__invoice___receipts__add_information_on_invoice', 'contractor_contracts__invoice___receipts__cancelling/reinstating_invoices',
                           'contractor_contracts__invoice___receipts__custom_invoice_upload', 'contractor_contracts__invoice___receipts__feedback/request',
                           'contractor_contracts__invoice___receipts__mismatch_information_on_invoice', 'contractor_contracts__invoice___receipts__other',
                           'contractor_contracts__invoice___receipts__payment_approvals') then 'Contracts Invoices' --#7 in Root Cause Revamp List
        when final_root_cause in ('contractor_contracts___deel_shield', 'contractor_contracts__managing__upgrade_to_deel_premium',
                           'contractor_contracts__setup__deel_premium_-_general_questions_and_information', 'deel_shield__client__amendment_questions',
                           'deel_shield__client__onboarding', 'deel_shield__client__sign-up_question', 'deel_shield__client__terminations',
                           'product_general__deel_shield__client', 'product_general__deel_shield__client__amendment_questions',
                           'product_general__deel_shield__client__onboarding', 'product_general__deel_shield__client__payment_issues/questions',
                           'product_general__deel_shield__client__sign-up_question', 'product_general__deel_shield__client__terminations',
                           'product_general__deel_shield__client__upgrade_requests', 'product_general__deel_shield__employee__contract_questions',
                           'product_general__deel_shield__employee__onboarding') then 'Contracts - Shield' --#16 in Root Cause Revamp List
        when final_root_cause in ('payments__deel_advance__cancellation_request', 'payments__deel_advance__eligibility_issues/questions',
                           'payments__deel_advance__feedback/request', 'payments__deel_advance__fees_or_fx',
                           'payments__deel_advance__general_information', 'payments__deel_advance__limits',
                           'payments__deel_advance__other', 'payments__deel_advance__repayment_issues',
                           'payments__deel_advance__request_status_/_rejection_reason') then 'Deel Advance' --#9 in Root Cause Revamp List
        when final_root_cause in ('payments__deel_card__cancel_card', 'payments__deel_card__card restrictions__atm_withdrawals',
                           'payments__deel_card__card restrictions__limits', 'payments__deel_card__card restrictions__supported_methods',
                           'payments__deel_card__card restrictions__unsupported_merchants', 'payments__deel_card__card_delivery',
                           'payments__deel_card__card_replacement/card_cancellation', 'payments__deel_card__card_verification_issues',
                           'payments__deel_card__eligibility_issues/questions', 'payments__deel_card__feedback/request',
                           'payments__deel_card__fees_or_fx', 'payments__deel_card__funds_missing_from_wallet',
                           'payments__deel_card__general_information', 'payments__deel_card__how_to_fund_or_withdraw_balance_from_card',
                           'payments__deel_card__incident/outage', 'payments__deel_card__other', 'payments__deel_card__physical_card_availability',
                           'payments__deel_card__refund_did_not_arrive_to_wallet', 'payments__deel_card__switch_to_mastercard__eligibility_change',
                           'payments__deel_card__switch_to_mastercard__eligible_user', 'payments__deel_card__switch_to_mastercard__ineligible_user',
                           'payments__deel_card__transactions__disputes', 'payments__deel_card__transactions__otp_issues',
                           'payments__deel_card__transactions__refunds', 'payments__deel_card__transactions__transaction_failed',
                           'payments__deel_card__transactions__transaction_issues', 'payments__deel_card__transactions__transaction_report_request',
                           'payments__deel_card__transactions_issues', 'payments__deel_card__verification__information_update',
                           'payments__deel_card__verification__verification_issues') then 'Deel Card' --#30 in Root Cause Revamp List
        when final_root_cause in ('eor__client__msa/sow_redlining', 'eor__client__payroll_adjustment', 'eor__client__terminating_a_contract',
                           'eor__employee__change_personal_information', 'eor__employee__employee_app_issue',
                           'eor__employee__employment_agreement_question_or_issue', 'eor__employee__feedback/request', 'eor__employee__other',
                           'eor__employee__payroll_adjustments', 'eor__employee__payslip_availibility',
                           'eor__employee__payslip_payment_question_or_issue', 'eor__managing_existing_contract__client_tools__deposit_refund',
                           'eor__managing_existing_contract__client_tools__termination_of_contracts',
                           'eor__managing_existing_contract__client_tools__tracking_termination_status',
                           'eor__managing_existing_contract__employee_tools__benefit_of_pensions_issues',
                           'eor__managing_existing_contract__employee_tools__time-off_requests',
                           'eor__managing_existing_contract__eor_invoices__invoice_detail_request_salary_calculation_pro_rated',
                           'eor__managing_existing_contract__health_benefits__contribution_changes',
                           'eor__managing_existing_contract__health_benefits__enrollment_questions_or_issues',
                           'eor__managing_existing_contract__health_benefits__other',
                           'eor__managing_existing_contract__health_benefits__payout__allowance_wasn''t_paid_to_employee',
                           'eor__managing_existing_contract__payroll__payroll_adjustment__amount_to_add_to_adjustment',
                           'eor__managing_existing_contract__payroll__payroll_adjustment__cutoff_and_payout_date__confirmation_of_date',
                           'eor__managing_existing_contract__payroll__payroll_adjustment__cutoff_and_payout_date__request_include_adjustment_after_cutoff',
                           'eor__managing_existing_contract__payroll__payroll_adjustment__product_guidance__cancel_or_remove_items',
                           'eor__managing_existing_contract__payroll__payroll_adjustment__product_guidance__change_existing_adjustment_items',
                           'eor__managing_existing_contract__payroll__payroll_adjustment__product_guidance__how_to_submit',
                           'eor__managing_existing_contract__payroll__payroll_adjustment__product_guidance__item_type_clarification_and_assistance',
                           'eor__managing_existing_contract__payroll__payroll_adjustment__product_guidance__use_case',
                           'eor__managing_existing_contract__payroll__payroll_adjustment__status_submitted_items',
                           'eor__managing_existing_contract__payroll__payroll_adjustment_product_guidance',
                           'eor__managing_existing_contract__payroll_adjustment',
                           'eor__managing_existing_contract__payroll_adjustment__general_guidance',
                           'eor__managing_existing_contract__payslip__item_salary_calculation_pro_rated', 'eor__employee__bank_information_change',
                           'eor__managing_existing_contract__pension__enrollment_questions_or_issues', 'eor__managing_existing_contract__pension__other',
                           'eor__managing_existing_contract__terminations__deposit_refund', 'eor__managing_existing_contract__terminations__final_payment_breakdown',
                           'eor__managing_existing_contract__terminations__initiating_a_termination_request', 'eor__managing_existing_contract__terminations__other',
                           'eor__managing_existing_contract__terminations__tracking_termination_status', 'eor__managing_existing_contract__time-off__other_leaves',
                           'eor__managing_existing_contract__time-off__parental/maternal_leaves', 'eor__managing_existing_contract__time-off__pto',
                           'eor__managing_existing_contract__time-off__public_holidays', 'eor__managing_existing_contract__time-off__sick_leaves', 'eor__other__',
                           'eor__setup_stage__employee__employment_letter_requests') then 'EOR Active contracts & Terminations' --#50 in Root Cause Revamp List
        when final_root_cause in ('eor__employee__benefits_question_or_issue', 'eor__managing_existing_contract__health_benefits__coverage_questions',
                           'eor__managing_existing_contract__health_benefits__opt-out_request',
                           'eor__managing_existing_contract__health_benefits__payout__allowance_wasn_t_paid_to_employee',
                           'eor__managing_existing_contract__health_benefits__payout__contribution_changes',
                           'eor__managing_existing_contract__health_benefits__payout__incorrect_payment_amount',
                           'eor__managing_existing_contract__health_benefits__plan_change',
                           'eor__managing_existing_contract__pension__contribution_changes',
                           'eor__managing_existing_contract__pension__coverage_questions',
                           'eor__managing_existing_contract__pension__opt-out_request') then 'Benefits' --#10 in Root Cause Revamp List
        when final_root_cause in ('eor__before_the_setup__eor_country_availability', 'eor__before_the_setup__general_country_information',
                           'eor__before_the_setup__general_country_information__benefits/timeoff/holidays/extra_details',
                           'eor__before_the_setup__general_country_information__employee_onboarding_requirements',
                           'eor__before_the_setup__general_country_information__employee_visa_requirements',
                           'eor__before_the_setup__general_country_information__hiring_and_payment_requirements',
                           'eor__before_the_setup__general_country_information__hiring_cost_details',
                           'eor__before_the_setup__providing_ea_templates', 'eor__client__amendment_of_a_contract',
                           'eor__client__eor_partner_requests', 'eor__client__feedback/request', 'eor__client__other',
                           'eor__client__quote_status_or_inquiry', 'eor__client__setting_up_a_contract',
                           'eor__employee__compliance_documents', 'eor__setup_stage__employee_onboarding__agreement_not_sent',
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
                           'eor__setup_stage__quote__adjusting_management_fee', 'eor__setup_stage__quote__deposit_-_common_questions/issues',
                           'eor__setup_stage__quote__quote_items_clarification') then 'EOR Onboarding' --#34 in Root Cause Revamp List
        when final_root_cause in ('eor__managing_existing_contract__amendments__cancel_amendment',
                           'eor__managing_existing_contract__amendments__initate_amendment_request',
                           'eor__managing_existing_contract__amendments__off-platform_amendments',
                           'eor__managing_existing_contract__amendments__start_date_amendment',
                           'eor__managing_existing_contract__amendments__status_of_amendment',
                           'eor__managing_existing_contract__client_tools__amendments',
                           'eor__managing_existing_contract__client_tools__off-platform_amendments',
                           'eor__managing_existing_contract__client_tools__status_of_amendment',
                           'eor__setup_stage__client__adjusting_management_fees_on_quotes',
                           'eor__setup_stage__client__common_questions/issues', 'eor__setup_stage__client__msa/sow_clarification',
                           'eor__setup_stage__client__quote_items_clarification', 'eor__setup_stage__client__requests_to_change_msa/sow__redlining_',
                           'eor__setup_stage__client__setting_up_fte_contract_overview',
                           'eor__setup_stage__employee__agreement_not_sent', 'eor__setup_stage__employee__agreement_with_incorrect_details',
                           'eor__setup_stage__employee__clauses_clarification', 'eor__setup_stage__employee__compliance_documents',
                           'eor__setup_stage__employee__compliance_documents__onboarding_documents',
                           'eor__setup_stage__employee__employee_agreement_amendment_request__redlining_',
                           'eor__setup_stage__employee__personal_information_changes',
                           'eor__setup_stage__employee_onboarding__compliance_documents',
                           'eor__setup_stage__employee_onboarding__personal_information_changes',
                           'eor__setup_stage__initial_setup__requests_to_change_msa/sow__redlining_') then 'EOR Amendements' --#25 in Root Cause Revamp List - eor__setup_stage__client__requests_to_change_msa/sow__redlining_ is dup in list
        when final_root_cause in ('contractor_contracts__managing__dpa_agreements', 'contractor_contracts__managing__equipment_agreements',
                           'contractor_contracts__managing__stock_options', 'eor__employee__stock_options', 'extra__hofy__equipment_questions',
                           'extra__hofy__hofy_support', 'extra__hofy__requesting_equipment', 'extra__wework__activation_questions/issues',
                           'extra__wework__cancellations', 'extra__wework__wework_questions', 'integrations__hofy__equipment_questions',
                           'integrations__hofy__hofy_support', 'integrations__hofy__invoices', 'integrations__hofy__requesting_equipment',
                           'integrations__hofy__returning_equipment', 'integrations__wework__activation_questions/issues',
                           'integrations__wework__cancellations', 'integrations__wework__invoices', 'integrations__wework__usage',
                           'integrations__wework__wework_questions', 'product_general__perks__code_not_working',
                           'product_general__perks__general_question_on_an_active_perk',
                           'product_general__perks__other') then 'Contracts - Extra' --#23 in Root Cause Revamp List
        when final_root_cause in ('global__payroll__general__other', 'global__payroll__setup',
                           'global_payroll__client_question__country_availability', 'global_payroll__client_question__country_specific_compliance',
                           'global_payroll__client_question__other', 'global_payroll__client_question__payments',
                           'global_payroll__client_question__payroll', 'global_payroll__country_specific',
                           'global_payroll__documentation_collection', 'global_payroll__employee__details_update',
                           'global_payroll__employee_onboarding', 'global_payroll__employee_question__details_update',
                           'global_payroll__employee_question__payslip__other', 'global_payroll__employee_question__payslip__salary_calculation',
                           'global_payroll__general__country_specific', 'global_payroll__general__hr', 'global_payroll__general__inquiry',
                           'global_payroll__general__legal', 'global_payroll__general__new_country_request', 'global_payroll__general_inquiry',
                           'global_payroll__legal', 'global_payroll__onboarding__employee_onboarding',
                           'global_payroll__onboarding__entity_onboarding', 'global_payroll__payroll___payments',
                           'global_payroll__payroll___payments__client_payroll_questions/issues',
                           'global_payroll__payroll___payments__employee_payment_questions', 'global_payroll__payslip__other',
                           'global_payroll__payslip__salary_calculation', 'global_payroll__reports___adjustments',
                           'gp__general__country_availability', 'gp__general__country_specific_compliance_', 'gp__general__other',
                           'gp__payment_question__client_payment_questions/issues',
                           'gp__payroll_question__payroll_question_by_client') then 'Global Payroll' --#34 in Root Cause Revamp List
        when final_root_cause in ('product_general__demo_call__scheduling_a_demo_call_-_apac', 'product_general__demo_call__scheduling_a_demo_call_-_emea',
                           'product_general__demo_call__scheduling_a_demo_call_-_nam_/_latam',
                           'product_general__global_hiring_toolkit__general_information',
                           'product_general__partnership_offerrings__partnership_offering',
                           'product_general__referrals_functionality__feedback/request',
                           'product_general__referrals_functionality__general_information_or_question',
                           'product_general__referrals_functionality__other') then 'Growth' --#8 in Root Cause Revamp List
        when final_root_cause in ('hris__employee_app__coworker_profile_page', 'hris__employee_app__home_page', 'hris__employee_app__profile_page',
                           'hris__employee_app__public_people_list', 'hris__employee_app__search_and_filters',
                           'hris__offboarding_flow__final_paycheck', 'hris__offboarding_flow__offboarding_timeline',
                           'hris__offboarding_flow__responsibility_transfer', 'hris__offboarding_flow__review_and_finish',
                           'hris__offboarding_flow__termination details', 'hris__offboarding_flow__work_email', 'hris__onboarding_flow__work_email',
                           'hris_employee_app_feedback/request', 'hris_employee_app_other', 'hris_offboarding_flow_feedback/request',
                           'hris_offboarding_flow_other') then 'HRIS Automation' --#16 in Root Cause Revamp List
        when final_root_cause in ('contractor_contracts__managing__contract_list_buttons_and_ui',
                           'contractor_contracts__people_list__find_contract_payment_details',
                           'contractor_contracts__people_list__general_question', 'contractor_contracts__people_list__product_feedback_',
                           'contractor_contracts__people_list__return_to_contracts_view',
                           'hris__direct_employee__creation__create_profile_and_invite_section',
                           'hris__direct_employee__creation__employee_section', 'hris__direct_employee__creation__employment_agreement_section',
                           'hris__direct_employee__creation__ob_section', 'hris__direct_employee__creation__review_and_finish_section',
                           'hris__direct_employee__creation__terms_section', 'hris__direct_employee__onboarding__address',
                           'hris__direct_employee__onboarding__employee_homepage',
                           'hris__direct_employee__onboarding__onboarding_checklist_additional_details',
                           'hris__direct_employee__onboarding__onboarding_checklist_bank_details',
                           'hris__direct_employee__onboarding__onboarding_checklist_completion_modal',
                           'hris__direct_employee__onboarding__password_creation', 'hris__direct_employee__onboarding__personal_details',
                           'hris__feedback/request', 'hris__people__profile__benefits', 'hris__people__profile__contracts',
                           'hris__people__profile__coworking', 'hris__people__profile__direct_manager_and_direct_reports',
                           'hris__people__profile__documents', 'hris__people__profile__employment_information_and_location',
                           'hris__people__profile__equipment', 'hris__people__profile__payments_and_expenses',
                           'hris__people__profile__personal_information', 'hris__people__profile__stock_options',
                           'hris__people__profile__time_off', 'hris__people_list__feedback/request', 'hris__people_list__hiring_types',
                           'hris__people_list__other', 'hris__people_list__payments', 'hris__people_list__people_summary_report',
                           'hris__people_list__search_and_filters', 'hris__people_list__statuses', 'hris__profile_edits__contract_details',
                           'hris__profile_edits__direct_manager', 'hris__profile_edits__direct_reports',
                           'hris__profile_edits__employment_information', 'hris__profile_edits__location',
                           'hris__profile_edits__personal_information', 'hris_direct_employee_creation_feedback/request',
                           'hris_direct_employee_creation_other', 'hris_direct_employee_onboarding_feedback/request',
                           'hris_direct_employee_onboarding_other', 'hris_fees_and_invoices', 'hris_profile_edits_feedback/request',
                           'hris_profile_edits_other', 'hris_reports', 'hris_reports_feedback/request', 'hris_reports_other',
                           'product_general__reports__feedback/request', 'product_general__reports__general_information',
                           'product_general__reports__issue_with_an_exisitng_report',
                           'product_general__reports__other') then 'HRIS Core' --#57 in Root Cause Revamp List
        when final_root_cause in ('account__log_in__system_downtime', 'compliance__approval', 'compliance__rejection',
                           'customer_success__calendar_event_notification', 'g2__contractor_temp', 'global_payroll__entity_onboarding',
                           'global_payroll__hr', 'global_payroll__new_country_request', 'global_payroll__special_payments',
                           'other__csm_account_transition', 'other__duplicate_conversation__duplicate_conversation', 'other__internal_email',
                           'other__random/spam__random/spam', 'other__user_s_issue_or_question_is_unclear',
                           'other__user_is_non-responsive_from_the_initial_message', 'product_general__general_info__country_availibility',
                           'product_general__general_info__general', 'product_general__general_info__job/career_options',
                           'product_general__general_info__service_fees_inquiry', 'product_general__insurance__general_information_or_questions',
                           'product_general__insurance__not_able_to_request_a_quote', 'product_general__insurance__other',
                           'product_general__other__other', 'roots__set_up', 'roots__syncing_issues',
                           'sorted__general_questions') then 'Other' --#26 in Root Cause Revamp List
        when final_root_cause in ('integrations__bamboohr__feedback/request', 'integrations__bamboohr__other',
                           'integrations__bamboohr__setting_up_the_integration', 'integrations__bamboohr__syncing_issues',
                           'integrations__expensify__setting_up_the_integration', 'integrations__expensify__syncing_issues',
                           'integrations__google_workspace__setting_up_the_integration', 'integrations__google_workspace__syncing_issues',
                           'integrations__hibob__feedback_request', 'integrations__hibob__setting_up_the_integration',
                           'integrations__hibob__syncing_issues', 'integrations__microsoft_azure_ad', 'integrations__netsuite__feedback/request',
                           'integrations__netsuite__other', 'integrations__netsuite__setting_up_the_integration',
                           'integrations__netsuite__syncing_issues', 'integrations__okta', 'integrations__onelogin',
                           'integrations__other__feedback/request', 'integrations__other__other',
                           'integrations__quickbooks__qbo___setting_up_the_integration', 'integrations__quickbooks__qbo___syncing_issues',
                           'integrations__quickbooks__qbo___feedback/request', 'integrations__quickbooks__qbo___other',
                           'integrations__roots__setting_up_the_integration', 'integrations__roots__syncing_issues',
                           'integrations__roots_feedback/request', 'integrations__saml', 'integrations__sso_other',
                           'integrations__xero__feedback/request', 'integrations__xero__other', 'integrations__xero__setting_up_the_integration',
                           'integrations__xero__syncing_issues') then 'Integrations' --#33 in Root Cause Revamp List
        when final_root_cause in ('eor__client__visa_availibility_or_inquiry', 'eor__employee_visa__requesting_visa_sponsorship',
                           'eor__employee_visa__uploading_visa_or_proof_of_work_documents', 'eor__employee_visa__visa_for_business_travel',
                           'eor__employee_visa__visa_invoicing', 'eor__employee_visa__visa_sponsorship_request_status',
                           'eor__employee_visa__visa_termination', 'eor__setup_stage__client__requesting_visa_sponsorship',
                           'eor__setup_stage__employee__compliance_documents__visa_or_proof_of_work_documents',
                           'eor__setup_stage__employee_visa__requesting_visa_sponsorship',
                           'eor__setup_stage__employee_visa__uploading_visa_or_proof_of_work_documents',
                           'eor__setup_stage__employee_visa__visa_for_business_travel', 'eor__setup_stage__employee_visa__visa_invoicing',
                           'eor__setup_stage__employee_visa__visa_sponsorship_request_status',
                           'eor__setup_stage__employee_visa__visa_termination') then 'EOR Mobility' --#15 in Root Cause Revamp List
        when final_root_cause in ('account__client_setup__edd_verification', 'account__contractor_setup__account_verification',
                           'account__contractor_setup__changing_personal_details', 'account__contractor_setup__compliance_documents',
                           'account__contractor_setup__general_information_or_questions', 'account__contractor_setup__signup_before_invite__forex',
                           'account__contractor_setup__signup_before_invite__general', 'account__general__other',
                           'account__verifications__client_edd_verification',
                           'account__verifications__contractor_verification__details_on_existing_manual_verification_request',
                           'account__verifications__contractor_verification__failed_veriff_verification',
                           'account__verifications__contractor_verification__general_verification_related_questions',
                           'account__verifications__contractor_verification__unable_to_submit_manual_verification',
                           'account__verifications__kyc__details_on_existing_manual_verification_request',
                           'account__verifications__kyc__expired_docs', 'account__verifications__kyc__rejection_reason',
                           'account__verifications__kyc__technical_issues', 'compliance__client_verification___edd2', 'compliance__edd_1',
                           'compliance__edd_2', 'compliance__kyc_approval', 'contractor_contracts___background_check_request',
                           'eor__setup_stage__employee__access_to_employee_app', 'eor__setup_stage__employee_onboarding__access_to_employee_app',
                           'other__soc2_and_soc3_request', 'sso__okta',
                           'sso__onelogin', 'sso__other') then 'Account Onboarding' --#28 in Root Cause Revamp List
        when final_root_cause in ('account__general__email_change', 'account__general__email_verification', 'account__general__feedback/request',
                           'account__log_in__other',
                           'account__log_in__password_reset_issues') then 'Log-in & Email' --#5 in Root Cause Revamp List
        when final_root_cause in ('customer_success___employee_partner_migration', 'customer_success__churn_risk',
                           'customer_success__client_relationship_check_in_or_follow_up', 'customer_success__expansion_request',
                           'customer_success__introduction_email', 'customer_success__meeting_follow_up', 'customer_success__meeting_request',
                           'customer_success__norah_feedback/escalation', 'customer_success__onboarding__check_in',
                           'customer_success__onboarding__contract_building', 'customer_success__onboarding__country_specific_query',
                           'customer_success__onboarding__handoff', 'customer_success__onboarding__initial_training',
                           'customer_success__onboarding__payments_query', 'customer_success__onboarding__scheduling_meeting',
                           'customer_success__onboarding__training_reinforcement', 'customer_success__partner_request',
                           'customer_success__payment_reminder', 'customer_success__qbr_meeting_request',
                           'customer_success__termination_status') then 'Customer Success' --#20 in Root Cause Revamp List
        when final_root_cause in ('eor__managing_existing_contract__eor_invoices__invoice_detail_request_management_fee_discrepancy',
                           'payments__client_payments__auto-payment_issues', 'payments__client_payments__bank_details_information',
                           'payments__client_payments__emails/notifications_issues', 'payments__client_payments__eta_for_payment_to_reach_deel',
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
                           'payments__client_payments__feedback/request', 'payments__client_payments__fees_or_fx',
                           'payments__client_payments__general_information_of_payments_on_deel', 'payments__client_payments__invoice_questions',
                           'payments__client_payments__off-cycle_payments', 'payments__client_payments__other',
                           'payments__client_payments__other_payment_issue__auto-payment',
                           'payments__client_payments__other_payment_issue__deel_reference',
                           'payments__client_payments__other_payment_issue__duplicate_payment',
                           'payments__client_payments__other_payment_issue__incident/outage',
                           'payments__client_payments__other_payment_issue__overdue_payment',
                           'payments__client_payments__other_payment_issue__overpayment/underpayment',
                           'payments__client_payments__other_payment_issue__statements/receipts',
                           'payments__client_payments__overdue_payments_issues', 'payments__client_payments__payment_amount_inquiry',
                           'payments__client_payments__payment_cancellation_request', 'payments__client_payments__payment_issues',
                           'payments__client_payments__receipt_issues/questions', 'payments__client_payments__refunds',
                           'payments__client_payments__setting_up_a_payment_method',
                           'payments__contractor_withdrawals__estimate_for_payment_to_be_on_balance__client_paid_late',
                           'payments__contractor_withdrawals__negative_balance_client_payment_failed') then 'Client Invoices' --#39 in Root Cause Revamp List
        when final_root_cause in ('payments__early_withdrawal__cancellation_request', 'payments__early_withdrawal__eligibility_issues',
                           'payments__early_withdrawal__fees_or_fx', 'payments__early_withdrawal__incident/outage',
                           'payments__early_withdrawal__withdrawal_issue') then 'Early Withdrawals' --#5 in Root Cause Revamp List
        when final_root_cause in ('eor__managing_existing_contract__employee_tools__payslip_availability',
                           'eor__managing_existing_contract__payroll__missing_items_in_payroll__missing_salary_payment',
                           'eor__managing_existing_contract__payroll__missing_salary_payment', 'eor__managing_existing_contract__payslip__other',
                           'eor__managing_existing_contract__payslip__payslip_availability',
                           'eor__managing_existing_contract__payslip__payslip_availability/missing_payslip',
                           'payments__employee_payroll__missing_salary_payment') then 'EOR Payout' --#7 in Root Cause Revamp List
        when final_root_cause in ('payments__contractor_withdrawals__auto-withdrawal_issues', 'payments__contractor_withdrawals__document_request__firc/noc',
                           'payments__contractor_withdrawals__document_request__mt103', 'payments__contractor_withdrawals__document_request__other',
                           'payments__contractor_withdrawals__duplicate/incorrect_payment_received_from_client',
                           'payments__contractor_withdrawals__emails/notifications_issues',
                           'payments__contractor_withdrawals__estimate_for_payment_to_be_on_balance',
                           'payments__contractor_withdrawals__estimate_for_payment_to_be_on_balance__before_payday',
                           'payments__contractor_withdrawals__feedback/request', 'payments__contractor_withdrawals__fees_or_rates_questions/issues',
                           'payments__contractor_withdrawals__general__adding_withdrawal_reference/description',
                           'payments__contractor_withdrawals__general__balance_to_be_withdrawn_after_30days',
                           'payments__contractor_withdrawals__general__supported_methods_country_currency_banks',
                           'payments__contractor_withdrawals__general__withdrawal_flow/how-to_withdraw',
                           'payments__contractor_withdrawals__general__withdrawals_to_third_party_account',
                           'payments__contractor_withdrawals__incident/outage', 'payments__contractor_withdrawals__mt103_request',
                           'payments__contractor_withdrawals__other', 'payments__contractor_withdrawals__request_for_deel_intermediary/bank_details',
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
                           'payments__contractor_withdrawals__withdrawal_cancellation', 'payments__contractor_withdrawals__withdrawal_eta_-_binance',
                           'payments__contractor_withdrawals__withdrawal_eta_-_coinbase', 'payments__contractor_withdrawals__withdrawal_eta_-_dlocal',
                           'payments__contractor_withdrawals__withdrawal_eta_-_general_info', 'payments__contractor_withdrawals__withdrawal_eta_-_jpm',
                           'payments__contractor_withdrawals__withdrawal_eta_-_payoneer', 'payments__contractor_withdrawals__withdrawal_eta_-_paypal',
                           'payments__contractor_withdrawals__withdrawal_eta_-_paysend', 'payments__contractor_withdrawals__withdrawal_eta_-_revolut',
                           'payments__contractor_withdrawals__withdrawal_eta_-_wise', 'payments__contractor_withdrawals__withdrawal_issue_-_binance',
                           'payments__contractor_withdrawals__withdrawal_issue_-_coinbase',
                           'payments__contractor_withdrawals__withdrawal_issue_-_dlocal',
                           'payments__contractor_withdrawals__withdrawal_issue_-_general_info',
                           'payments__contractor_withdrawals__withdrawal_issue_-_jpm', 'payments__contractor_withdrawals__withdrawal_issue_-_payoneer',
                           'payments__contractor_withdrawals__withdrawal_issue_-_paypal',
                           'payments__contractor_withdrawals__withdrawal_issue_-_paysend',
                           'payments__contractor_withdrawals__withdrawal_issue_-_revolut',
                           'payments__contractor_withdrawals__withdrawal_issue_-_wise', 'payments__early_withdrawal__feedback/request',
                           'payments__early_withdrawal__fees_mismatch', 'payments__early_withdrawal__general_information',
                           'payments__early_withdrawal__other',
                           'payments__other__other') then 'Withdrawals' --#56 in Root Cause Revamp List
        when final_root_cause in ('eor__managing_existing_contract__payroll__incorrect_payouts__incorrect_gross_salary',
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
                           'eor__managing_existing_contract__terminations__final_payout__vacation_accrual_payout') then 'Payroll Payouts' --#15 in Root Cause Revamp List
        when final_root_cause in ('eor__managing_existing_contract__employee_tools__payslip/payment_items_inquiries',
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
                           'eor__managing_existing_contract__time-off__time-off_payment_calculation') then 'Payroll Payslips' --#13 in Root Cause Revamp List
        when final_root_cause in ('eor__managing_existing_contract__payroll_adjustment__taxation_question',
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
                           'eor__managing_existing_contract__payroll_taxes__taxation_on_adjustments') then 'Payroll Taxes' --#12 in Root Cause Revamp List
        when final_root_cause in ('eor__managing_existing_contract__client_tools__eor_contract_invoice_questions',
                           'eor__managing_existing_contract__eor_invoices__incorrect_amount',
                           'eor__managing_existing_contract__eor_invoices__incorrect_deposit_amount',
                           'eor__managing_existing_contract__eor_invoices__invoice_detail_request',
                           'eor__managing_existing_contract__eor_invoices__missing_items_from_invoice',
                           'eor__managing_existing_contract__eor_invoices__off-cycle_invoice',
                           'eor__managing_existing_contract__eor_invoices__other_item',
                           'eor__managing_existing_contract__eor_invoices__salary_calculation',
                           'eor__managing_existing_contract__payroll__invoice_items_clarification',
                           'eor__managing_existing_contract__payroll__invoices', 'eor__managing_existing_contract__eor_invoices__salary_calculation__general_calculation_dispute',
                           'eor__managing_existing_contract__payslip__payslip_missing_from_employee') then 'Payroll Invoices' --#11 in Root Cause Revamp List
        when final_root_cause in ('account__client_setup__changing_personal/company_details',
                           'account__client_setup__setting_permissions_for_team_members',
                           'account__client_setup__setting_up_teams') then 'Organization Management' --#3 in Root Cause Revamp List
        when final_root_cause in ('account__contractor_setup__changing_account_type', 'account__general__delete_account',
                           'account__general__possible_account_take_over', 'account__log_in__2fa_reset', 'account__other__other',
                           'contractor_contracts__setup__filling_the_tax_forms', 'product_general__notifications__feedback/request',
                           'product_general__notifications__general_info/changes_to_notification_settings', 'product_general__notifications__other',
                           'product_general__notifications__remove_from_mailing_list', 'product_general__taxes__1099_inquiry_/_submission',
                           'product_general__taxes__feedback/request', 'product_general__taxes__form_type_change',
                           'product_general__taxes__general_information', 'product_general__taxes__incorrect_amount_on_display',
                           'product_general__taxes__other') then 'Platform' --#16 in Root Cause Revamp List
        when final_root_cause = 'deel_hr_automation_domain' then 'Deel HR Automation'
        when final_root_cause = 'deel_hr_core_domain' then 'Deel HR Core'
        when final_root_cause in ('deel_hr__deel_engage__pto', 'hris__deel_engage') then 'Deel Engage'
    end as root_cause_domain_mapping

    from cte_to_include_deel_custom_logic_in_all_events as de
    left join filter_to_exclude_sessions_cohere_logic as co
        on de._session_id = co._session_id
    where de._session_id is not null
)

select
    -- IDs
    r._session_id,
    r.zendesk_ticket_id,
    r._user_id,

    -- Strings
    r.enduser_profile_type,
    r.workflow_name,
    r.final_root_cause,
    r.session_category, ---deel custom logic
    r.agent_email,
    p.email as user_email,
    r.root_cause_domain_mapping as domain,

    -- Numerics


    -- Booleans
    r.is_deflected, --cohere logic
    r.following_user_session_created_at,
    r.following_user_session_is_deflected,
    r.time_between_sessions,
    r.rank,
    r.is_session_included, --cohere logic

    -- Dates


    -- Timestamps
    r.created_at

from
    root_cause_filtering as r
left join {{ ref('dim_profile') }} as p
    on r._user_id = p.profile_id





