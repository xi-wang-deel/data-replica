view: derived_lifecycle_quality_framework {
  derived_table: {
    sql:
    with
    entities_onboarding_date as (
        select
            distinct
            cs.entity_id,
            max(cs.created_date) as onboarding_start_date,
            cs.success_plan_status,
            cs.success_plan_type,
            cs.is_cancelled,
            cs.cancelled_date,
            max(cs.current_expected_go_live_date) as current_expected_go_live_date
        from analytics.customer_success.cs_onboarding as cs
            left join analytics.salesforce.salesforce_opportunities as so
                on cs.sf_opportunity_id = so.opportunity_id
        where
                cs.success_plan_status is null or cs.success_plan_status not in ('Created in Error', 'False Handoff')
            --and cs.is_cancelled = FALSE
        group by all
),

gp_entities as (
    select
        distinct
        gpe.organization_id,
        gpe.payroll_legal_entity_id,
        gpe.created_at::date as entity_created_date,
        gpe.gp_enabled_at,
        sp.onboarding_start_date,
        sp.success_plan_status,
        sp.is_cancelled as is_success_plan_cancelled,
        sp.cancelled_date as success_plan_cancellation_date,
        gpe.first_regular_payroll_cycle_completed_at::date <= current_date as is_onboarding_completed,
        sp.current_expected_go_live_date,
        coalesce(gpe.first_regular_payroll_cycle_completed_at, sp.current_expected_go_live_date) as onboarding_completed_date,
        case when sp.entity_id is null then 'Yes' else 'No' end as is_missing_success_plan,
        gpe.first_regular_payroll_cycle_completed_at,
        case when gpe.first_regular_payroll_approved_at is not null and gpe.first_regular_payroll_cycle_completed_at is not null then 1 else 0 end as is_first_regular_payroll_cycle_approved_and_completed,
        gpe.first_parallel_payroll_cycle_completed_at,
        case when gpe.first_parallel_payroll_approved_at is not null and gpe.first_parallel_payroll_cycle_completed_at is not null then 1 else 0 end as is_first_parallel_payroll_cycle_approved_and_completed
    from analytics.payroll.dim_gp_entities as gpe
        left join entities_onboarding_date as sp
            on gpe.payroll_legal_entity_id = sp.entity_id
    where
            gpe.has_embedded_payroll_enabled = FALSE
        and gpe.is_soft_gp_enabled = FALSE
        and gpe.payroll_legal_entity_id != 389152
),

/*########################/
/### UNDERSTANDABILITY ###/
/########################*/

/***********************/
/*** Zendesk Tickets ***/
/***********************/

zendesk_tickets_root_cause as (
    select 'account_onboarding__global_onboarding__tracker_issues' as support_root_cause
    union all
    select 'customer_success__onboarding__check_in'
    union all
    select 'customer_success__onboarding__country_specific_query'
    union all
    select 'customer_success__onboarding__handoff'
    union all
    select 'customer_success__onboarding__payments_query'
    union all
    select 'customer_success__onboarding__scheduling_meeting'
    union all
    select 'global_payroll__client_question/issue'
    union all
    select 'global_payroll__country_availability_and_compliance'
    union all
    select 'global_payroll__deposits'
    union all
    select 'global_payroll__expense_submission'
    union all
    select 'global_payroll__gp_funding_requests'
    union all
    select 'global_payroll__invoices_and_payments'
    union all
    select 'global_payroll__payroll_questions'
),

entities_opened_zd_ticket as (
    select
        organization_id::int as organization_id,
        created_at::date as ticket_created_date,
        support_case_id,
        support_root_cause,
        support_case_closed_by,
        escalations
    from analytics.ops.fact_ops_support_cases
    where
            support_root_cause in (select * from zendesk_tickets_root_cause)
        and domain is not null
        and is_outbound = FALSE
),

orgs_and_zd_tickets as (
    select
        gpe.organization_id,
        gpe.payroll_legal_entity_id,
        zd.support_case_id,
        zd.support_root_cause,
        zd.support_case_closed_by,
        gpe.onboarding_completed_date
    from gp_entities as gpe
        left join entities_opened_zd_ticket as zd
            on gpe.organization_id = zd.organization_id
    where
        zd.ticket_created_date::date <= gpe.onboarding_completed_date
),

zendesk_tickets_agg as (
    select
        organization_id,
        payroll_legal_entity_id,
        count(distinct support_case_id) as number_of_zendesk_tickets,
        count(distinct case when support_case_closed_by = 'AI' then support_case_id end) as number_of_zendesk_tickets_handled_by_ai,
        count(distinct case when support_case_closed_by = 'agent' then support_case_id end) as number_of_zendesk_tickets_handled_by_agent
    from orgs_and_zd_tickets
    group by all
),

avg_zd_tickets_created_per_entity as (
    select round(avg(number_of_zendesk_tickets),1) as avg_zd_tickets_per_entity
    from zendesk_tickets_agg
),

zendesk_tickets_passed_criteria as (
    select
        gpe.organization_id,
        gpe.payroll_legal_entity_id,
        zd.number_of_zendesk_tickets as number_of_zendesk_tickets,
        case when coalesce(zd.number_of_zendesk_tickets, 0) < (select avg_zd_tickets_per_entity from avg_zd_tickets_created_per_entity) then 1 else 0 end as metric_1_passed
    from gp_entities as gpe
        left join zendesk_tickets_agg as zd
            on gpe.payroll_legal_entity_id = zd.payroll_legal_entity_id
),

/************************/
/*** AI Conversations ***/
/************************/

ai_conversations as (
    select
        gpe.organization_id,
        gpe.payroll_legal_entity_id,
        ai_conv.conversation_id,
        ai_conv.user_type,
        ai_conv.profile_type,
        ai_conv.user_category,
        ai_conv.channel,
        ai_conv.chat_support_conversation_status,
        ai_conv.ticket_ids,
        ai_conv.question,
        ai_conv.answer,
        ai_conv.zd_root_cause
    from gp_entities as gpe
        left join analytics.deel_ai.fact_deel_ai_conversations as ai_conv
            on gpe.organization_id = ai_conv.organization_id
    where
            ai_conv.created_at::date <= gpe.onboarding_completed_date
        and ai_conv.profile_type = 'client'
        --and ai_conv.chat_support_conversation_status is not null
        --and ai_conv.chat_support_conversation_status != 'escalated'
        and ai_conv.zd_root_cause in (select * from zendesk_tickets_root_cause)
),

ai_conversations_agg as (
    select
        organization_id,
        payroll_legal_entity_id,
        --count(distinct payroll_legal_entity_id) as count_entities,
        count(distinct conversation_id) as number_of_ai_conversations,
        count(distinct case when (chat_support_conversation_status is null and ticket_ids is null) or (chat_support_conversation_status != 'escalated') then conversation_id end) as number_of_ai_conversations_not_escalated
    from ai_conversations
    group by all
),

avg_ai_conversations_created_per_entity as (
    select
        round(avg(number_of_ai_conversations),1) as avg_ai_converstions_per_entity,
        round(avg(number_of_ai_conversations_not_escalated),1) as avg_ai_converstions_not_escalated_per_entity
    from ai_conversations_agg
),

ai_conversations_passed_criteria as (
    select
        gpe.organization_id,
        gpe.payroll_legal_entity_id,
        ai_conv.number_of_ai_conversations_not_escalated as number_of_ai_conversations_not_escalated,
        case when coalesce(ai_conv.number_of_ai_conversations_not_escalated, 0) < (select avg_ai_converstions_not_escalated_per_entity from avg_ai_conversations_created_per_entity) then 1 else 0 end as metric_3_passed
    from gp_entities as gpe
        left join ai_conversations_agg as ai_conv
            on gpe.payroll_legal_entity_id = ai_conv.payroll_legal_entity_id
),

/********************/
/*** Missed steps ***/
/********************/

entities_with_contracts_ao_basic_tasks as (
    select
        gpe.payroll_legal_entity_id,
        count(distinct feit.implementation_task_id) as number_of_tasks,
        count(distinct case when task_status != 'COMPLETED' then feit.implementation_task_id end) as number_of_not_completed_tasks,
        count(distinct dgem.contract_oid) as number_of_contracts
    from analytics.payroll.dim_gp_entities as gpe
        left join analytics.payroll.fact_entity_implementation_tasks as feit
            on gpe.payroll_legal_entity_id = feit.legal_entity_id
        left join analytics.payroll.dim_gp_employments as dgem
            on gpe.payroll_legal_entity_id = dgem.payroll_legal_entity_id
        left join analytics.platform.fact_admin_tags as fat
            on gpe.organization_id = fat.organization_id
    group by all
),

payroll_basic_implementation_tasks_agg as (
    select
        gpe.payroll_legal_entity_id,
        coalesce(ecbt.number_of_tasks,0) as number_of_basic_tasks,
        coalesce(ecbt.number_of_not_completed_tasks, 0) as number_of_not_completed_tasks,
        case when number_of_basic_tasks >= 1 then true else false end as has_pit_basic_tasks,
        feit.implementation_task_id,
        feit.task_type,
        feit.task_status,
        feit.task_completed_at,
        feit.task_due_at
    from analytics.payroll.dim_gp_entities as gpe
        left join entities_with_contracts_ao_basic_tasks as ecbt
            on gpe.payroll_legal_entity_id = ecbt.payroll_legal_entity_id
        left join analytics.payroll.fact_entity_implementation_tasks as feit
            on gpe.payroll_legal_entity_id = feit.legal_entity_id
),

pit_basic_tasks_passed_criteria as (
    select
        distinct
        gpe.payroll_legal_entity_id,
        pit_tasks.has_pit_basic_tasks,
        coalesce(pit_tasks.number_of_basic_tasks, 0) as number_of_basic_tasks,
        coalesce(pit_tasks.number_of_not_completed_tasks, 0) as number_of_not_completed_tasks,
        case when coalesce(pit_tasks.number_of_not_completed_tasks, 0) >= 1 then 0 else 1 end as metric_5_passed
    from gp_entities as gpe
        left join payroll_basic_implementation_tasks_agg as pit_tasks
            on gpe.payroll_legal_entity_id = pit_tasks.payroll_legal_entity_id
),

/*********************/
/*** Drop-off rate ***/
/*********************/

entities_dropped_in_onboarding as (
    select
        payroll_legal_entity_id,
        case when is_success_plan_cancelled = true then 0 else 1 end as metric_6_passed
    from gp_entities
    where is_success_plan_cancelled = true
),

/************************/
/*** Product Feedback ***/
/************************/

product_feedback_tickets_without_admin_link as (
    select
        count(distinct fji.issue_key) as number_of_product_feedback_tickets,
        count(distinct case when fji.pf_client_admin_link is null then fji.issue_key end) as number_of_null_product_feedback_tickets,
        round(number_of_null_product_feedback_tickets::float / number_of_product_feedback_tickets::float, 2) as pct_null_org_in_product_feedback_tickets
    from analytics.jira.fact_jira_issues as fji
    where
            fji.project_name = 'Product feedback'
        and fji.assignee_name in ('Charles Phillips', 'Chrisso Seidl', 'Irene Orsa Fanton', 'Louis Tissot', 'Saki Yamada')
),

product_feedback_tickets as (
    select
        gpe.organization_id,
        fji.issue_id
    from gp_entities as gpe
        left join analytics.jira.fact_jira_issues as fji
            on gpe.organization_id = try_to_number(regexp_substr(fji.pf_client_admin_link, '/organizations/([0-9]+)', 1, 1, 'e', 1))
    where
            fji.project_name = 'Product feedback'
        and fji.assignee_name in ('Charles Phillips', 'Chrisso Seidl', 'Irene Orsa Fanton', 'Louis Tissot', 'Saki Yamada')
        and fji.created_at between gpe.onboarding_start_date and gpe.onboarding_completed_date
),

product_feedback_tickets_agg as (
    select
        organization_id,
        count(distinct issue_id) as number_of_product_feedback
    from product_feedback_tickets
    group by all
),

avg_product_feedback_tickets as (
    select
        round(avg(number_of_product_feedback),1) as avg_number_of_product_feedback
    from product_feedback_tickets_agg
),

product_feedback_passed_criteria as (
    select
        distinct
        gpe.organization_id,
        coalesce(number_of_product_feedback,0) as number_of_product_feedback,
        case when coalesce(number_of_product_feedback,0) <= (select avg_number_of_product_feedback from avg_product_feedback_tickets) then 1 else 0 end as metric_8_passed
    from gp_entities as gpe
        left join product_feedback_tickets_agg as pft
            on gpe.organization_id = pft.organization_id
),

/*********************************/
/*** Understandability Metrics ***/
/*********************************/

understandability_passed_critera as (
    select
        distinct
        gpe.organization_id,
        gpe.payroll_legal_entity_id,
        gpe.is_missing_success_plan,
        gpe.onboarding_start_date,
        gpe.onboarding_completed_date,

        --Zendesk Tickets
        zd_tickets.number_of_zendesk_tickets,
        zd_tickets.metric_1_passed as zendesk_passed_criteria,

        -- AI Conversations
        ai_conv.number_of_ai_conversations_not_escalated,
        ai_conv.metric_3_passed as ai_conversations_passed_criteria,

        -- PIT Tasks
        pit_tasks.number_of_basic_tasks,
        pit_tasks.number_of_not_completed_tasks,
        pit_tasks.metric_5_passed as pit_tasks_passed_criteria,

        -- Abandonment
        coalesce(drop_off.metric_6_passed,1) as drop_off_passed_criteria,

        -- Product Feedback
        product_feedback.number_of_product_feedback,
        product_feedback.metric_8_passed as product_feedback_passed_criteria,

        zendesk_passed_criteria + ai_conversations_passed_criteria + pit_tasks_passed_criteria + drop_off_passed_criteria + product_feedback_passed_criteria as num_metrics_passed,
    round(num_metrics_passed::float / 5, 2) as understandability_score

    from gp_entities as gpe
        left join zendesk_tickets_passed_criteria as zd_tickets
            on gpe.payroll_legal_entity_id = zd_tickets.payroll_legal_entity_id
        left join ai_conversations_passed_criteria as ai_conv
            on gpe.payroll_legal_entity_id = ai_conv.payroll_legal_entity_id
        left join pit_basic_tasks_passed_criteria as pit_tasks
            on gpe.payroll_legal_entity_id = pit_tasks.payroll_legal_entity_id
        left join entities_dropped_in_onboarding as drop_off
            on gpe.payroll_legal_entity_id = drop_off.payroll_legal_entity_id
        left join product_feedback_passed_criteria as product_feedback
            on gpe.organization_id = product_feedback.organization_id
    where
        gpe.onboarding_completed_date between '2025-01-01' and current_date
),

/*#################/
/### TIMELINESS ###/
/#################*/

/***************************************************/
/*** Time from activation to first payroll cycle ***/
/***************************************************/

entities_time_to_first_payroll as (
    select
        distinct
        organization_id,
        payroll_legal_entity_id,
        gp_enabled_at,
        first_regular_payroll_cycle_completed_at,
        first_parallel_payroll_cycle_completed_at,
        coalesce(first_regular_payroll_cycle_completed_at, first_parallel_payroll_cycle_completed_at) as first_payroll_cycle_completed_at,
        datediff('days', gp_enabled_at, first_payroll_cycle_completed_at) as time_to_first_payroll
    from gp_entities
    where
        is_first_regular_payroll_cycle_approved_and_completed or is_first_parallel_payroll_cycle_approved_and_completed
),

avg_time_to_first_payroll as (
    select avg(time_to_first_payroll) as avg_time_to_first_payroll
    from entities_time_to_first_payroll
),

time_to_first_payroll_passed_criteria as (
    select
        ttfp.*,
        case when ttfp.time_to_first_payroll <= 14 then 1 else 0 end as metric_9_passed
    from entities_time_to_first_payroll as ttfp
),

/********************************/
/*** Employee onboarding time ***/
/********************************/

ee_time_to_onboard as (
    select
        gpe.payroll_legal_entity_id,
        gpem.contract_oid,
        gpem.contract_status,
        gpem.contract_created_at,
        gpem.onboarding_completed_at,
        round(gpem.hours_to_onboard / 24,2) as days_to_onboard
    from gp_entities as gpe
        left join analytics.payroll.dim_gp_employments as gpem
            on gpe.payroll_legal_entity_id = gpem.payroll_legal_entity_id
    where
            gpem.contract_created_at < gpe.first_regular_payroll_cycle_completed_at
        and gpem.is_profiles_first_gp_contract = TRUE
        and gpem.contract_status in ('in_progress', 'completed', 'scheduled', 'onboarded')
),

avg_days_to_ee_onboarding as (
    select avg(days_to_onboard) as avg_days_to_ee_onboarding
    from ee_time_to_onboard
),

ee_avg_time_to_onboard as (
    select
        eetto.payroll_legal_entity_id,
        avg(days_to_onboard) as avg_days_to_onboard
    from ee_time_to_onboard as eetto
    where eetto.onboarding_completed_at is not null
    group by all
),

ee_time_to_onboard_passed_criteria as (
    select
        payroll_legal_entity_id,
        avg_days_to_onboard as days_to_onboard,
        case when avg_days_to_onboard <= 5 then 1 else 0 end as metric_10_passed
    from ee_avg_time_to_onboard
),

/********************************************************/
/*** Granular time breakdown by onboarding stage/task ***/
/********************************************************/

--Task order:
-- 1. activate_gp
-- 2. add_people
-- 3. upload_documents
-- 4. parallel_run
-- 5. first_payroll_cycle

implementation_tasks as (
    select
        gpe.payroll_legal_entity_id,
        pit.task_type,
        gpe.onboarding_start_date,
        gpe.gp_enabled_at,
        pit.task_completed_at,
        case when pit.task_type = 'activate_gp' then datediff('days', gpe.onboarding_start_date, pit.task_completed_at) else round(pit.task_leadtime_hours/24, 2) end as task_time_to_complete
    from gp_entities as gpe
        join analytics.payroll.fact_entity_implementation_tasks as pit
            on gpe.payroll_legal_entity_id = pit.legal_entity_id
    where
            pit.task_status = 'COMPLETED'
),

avg_time_to_complete_per_task_type as (
    select
        task_type,
        count(distinct payroll_legal_entity_id) as number_of_entities,
        avg(task_time_to_complete) as avg_time_to_complete_task
    from implementation_tasks
    where
            task_time_to_complete >= 0
    group by all
),

pit_task_completion_and_time_to_complete as (
    select
        distinct
        payroll_legal_entity_id,
        onboarding_start_date,
        gp_enabled_at,
        task_completed_at,
        max(case when task_type = 'activate_gp' and task_completed_at is not null then 1 else 0 end) as is_activate_gp_completed,
        max(case when task_type = 'activate_gp' then task_time_to_complete end) as activate_gp_time_to_complete,
        max(case when task_type = 'add_people' and task_completed_at is not null then 1 else 0 end) as is_add_people_completed,
        max(case when task_type = 'add_people' then task_time_to_complete end) as add_people_time_to_complete,
        max(case when task_type = 'upload_documents' and task_completed_at is not null then 1 else 0 end) as is_upload_documents_completed,
        max(case when task_type = 'upload_documents' then task_time_to_complete end) as upload_documents_time_to_complete,
        max(case when task_type = 'parallel_run' and task_completed_at is not null then 1 else 0 end) as is_parallel_run_completed,
        max(case when task_type = 'parallel_run' then task_time_to_complete end) as parallel_run_time_to_complete,
        max(case when task_type = 'first_payroll_cycle' and task_completed_at is not null then 1 else 0 end) as is_first_payroll_cycle_completed,
        max(case when task_type = 'first_payroll_cycle' then task_time_to_complete end) as first_payroll_cycle_time_to_complete
    from implementation_tasks
    group by all
),

pit_task_completion_pass_criteria as (
    select
        gpe.payroll_legal_entity_id,
        is_activate_gp_completed + is_add_people_completed + is_upload_documents_completed + is_parallel_run_completed + is_first_payroll_cycle_completed as number_tasks_completed,
        iff(is_activate_gp_completed + is_add_people_completed + is_upload_documents_completed + is_parallel_run_completed + is_first_payroll_cycle_completed = 5,1,0) as metric_11_1_passed,
        case when activate_gp_time_to_complete <= (select avg_time_to_complete_task from avg_time_to_complete_per_task_type where task_type = 'activate_gp') then 1 else 0 end as activate_gp_passed,
        case when add_people_time_to_complete <= (select avg_time_to_complete_task from avg_time_to_complete_per_task_type where task_type = 'add_people') then 1 else 0 end as add_people_passed,
        case when upload_documents_time_to_complete <= (select avg_time_to_complete_task from avg_time_to_complete_per_task_type where task_type = 'upload_documents') then 1 else 0 end as upload_documents_passed,
        case when parallel_run_time_to_complete <= (select avg_time_to_complete_task from avg_time_to_complete_per_task_type where task_type = 'parallel_run') then 1 else 0 end as parallel_run_passed,
        case when first_payroll_cycle_time_to_complete <= (select avg_time_to_complete_task from avg_time_to_complete_per_task_type where task_type = 'first_payroll_cycle') then 1 else 0 end as first_payroll_cycle_passed,
        iff(activate_gp_passed + add_people_passed + upload_documents_passed + parallel_run_passed + first_payroll_cycle_passed = 5,1,0) as metric_11_2_passed
    from gp_entities as gpe
        left join pit_task_completion_and_time_to_complete as pit
            on gpe.payroll_legal_entity_id = pit.payroll_legal_entity_id
),

/******************************************/
/*** Time from contract start to finish ***/
/******************************************/

ee_contracts_created_before_onboarding_completed as (
    select
        gpe.payroll_legal_entity_id,
        gpem.contract_created_at,
        gpem.contract_oid,
        gpe.first_regular_payroll_cycle_completed_at
    from gp_entities as gpe
        left join analytics.payroll.dim_gp_employments as gpem
            on gpe.payroll_legal_entity_id = gpem.payroll_legal_entity_id
    where
            gpem.contract_created_at < first_regular_payroll_cycle_completed_at
        and gpem.is_profiles_first_gp_contract = TRUE
        and gpem.contract_status in ('in_progress', 'completed', 'scheduled', 'onboarded')
),

time_to_create_ee_contracts as (
    select
        payroll_legal_entity_id,
        count(distinct contract_oid) as number_of_contracts,
        max(contract_created_at) as last_contract_created,
        min(contract_created_at) as first_contract_created,
        datediff('seconds', first_contract_created, last_contract_created) as seconds_to_create_contracts
    from ee_contracts_created_before_onboarding_completed
    group by all
),

time_to_create_ee_contracts_passed_criteria as (
    select
        payroll_legal_entity_id,
        number_of_contracts as contracts_created_before_onboarding_completed,
        seconds_to_create_contracts/86400 as days_between_first_last_contract_created,
        case when seconds_to_create_contracts/86400 <= 5 then 1 else 0 end as metric_12_passed
    from time_to_create_ee_contracts
),

/*******************************/
/*** Number of Parallel Runs ***/
/*******************************/

parallel_cycles as (
    select
        gpe.payroll_legal_entity_id,
        fpc.payroll_event_id,
        fpc.cycle_state,
        fpc.cycle_action_state,
        fpc.cycle_end_date as parallel_payroll_cycle_completed_at,
        gpe.first_regular_payroll_cycle_completed_at,
        case when parallel_payroll_cycle_completed_at < first_regular_payroll_cycle_completed_at and fpc.cycle_action_state = 'COMPLETE' then 1 else 0 end as is_parallel_run_before_onboarding_completion
    from gp_entities as gpe
        left join analytics.payroll.fact_payroll_cycles as fpc
            on gpe.payroll_legal_entity_id = fpc.payroll_legal_entity_id
    where fpc.payroll_event_type = 'PARALLEL'
),

parallel_cycles_aggregated as (
    select
        payroll_legal_entity_id,
        count(distinct case when is_parallel_run_before_onboarding_completion = 1 then payroll_event_id end) as number_of_parallel_cycles
    from parallel_cycles
    group by all
),

parallel_cycles_pass_criteria as (
    select
        payroll_legal_entity_id,
        number_of_parallel_cycles,
        case when number_of_parallel_cycles <= 1 then 1 else 0 end as metric_14_passed
    from parallel_cycles_aggregated
),

/***********************/
/*** Launch Date Met ***/
/***********************/

launch_date_met_pass_criteria as (
    select
        payroll_legal_entity_id,
        first_regular_payroll_cycle_completed_at,
        current_expected_go_live_date,
        onboarding_completed_date,
        case when first_regular_payroll_cycle_completed_at <= current_expected_go_live_date then 1 else 0 end as metric_15_passed
    from gp_entities
),

/***************************************************/
/*** Time spent on first 3 payrolls (normalized) ***/
/***************************************************/

total_time_to_complete_cycles as (
    select
        payroll_legal_entity_id,
        payroll_event_id,
        cycle_start_date,
        sum(time_to_complete_weekday_hours) as total_time_to_complete_cycle
    from analytics.rpt_payroll.rpt_payroll_processing_time_spent_per_cycle
    group by all
),

three_first_cycles as (
    select
        *,
        row_number() over (
          partition by payroll_legal_entity_id
          order by cycle_start_date
        ) as numer_of_payroll_cycle
    from total_time_to_complete_cycles
),

avg_time_to_complete_first_three_cycles as (
    select
        payroll_legal_entity_id,
        avg(total_time_to_complete_cycle) as avg_time_to_complete_first_three_cycles
    from three_first_cycles
    where numer_of_payroll_cycle <= 3
    group by all
),

avg_time_per_entity as (
    select avg(avg_time_to_complete_first_three_cycles) as total_avg_time_to_complete_first_three_cycles
    from avg_time_to_complete_first_three_cycles
),

time_to_complete_first_three_cycles_pass_criteria as (
    select
        gpe.payroll_legal_entity_id,
        avg_time_to_complete_first_three_cycles,
        case when avg_time_to_complete_first_three_cycles <= (select * from avg_time_per_entity) then 1 else 0 end as metric_13_passed
    from gp_entities as gpe
        left join avg_time_to_complete_first_three_cycles as atc
            on gpe.payroll_legal_entity_id = atc.payroll_legal_entity_id
),

/**************************/
/*** Timeliness Metrics ***/
/**************************/

timeliness_passed_critera as (
    select
        distinct
        gpe.organization_id,
        gpe.payroll_legal_entity_id,
        gpe.is_missing_success_plan,
        gpe.onboarding_start_date,
        gpe.onboarding_completed_date,

        -- Time to First Payroll
        time_to_first_payroll.time_to_first_payroll,
        time_to_first_payroll.metric_9_passed as time_to_first_payroll_passed_criteria,

        -- EE Onboarding Time
        ee_time_to_onboard.days_to_onboard as ee_days_to_onboard,
        ee_time_to_onboard.metric_10_passed as ee_time_to_onboard_passed_criteria,

        -- PIT tasks Completed
        pit_task_completion.number_tasks_completed as number_pit_tasks_completed,
        pit_task_completion.metric_11_1_passed as pit_tasks_passed_criteria,

        -- Time to Contracts Creation
        time_to_create_contract.days_between_first_last_contract_created,
        time_to_create_contract.metric_12_passed as time_to_create_contract_passed_criteria,

        -- Launch Date Met
        launch_date_met.metric_15_passed as launch_date_passed_criteria,

        -- Parallel Cycles Run
        parallel_cycles.number_of_parallel_cycles,
        parallel_cycles.metric_14_passed as parallel_cycles_passed_criteria,

        -- Time to Complete First Three Cycles
        time_to_complete_first_cycles.avg_time_to_complete_first_three_cycles,
        time_to_complete_first_cycles.metric_13_passed as time_to_complete_first_cycles_passed_criteria,

        coalesce(time_to_first_payroll_passed_criteria,0) + coalesce(ee_time_to_onboard_passed_criteria,0) + coalesce(pit_tasks_passed_criteria,0) + coalesce(time_to_create_contract_passed_criteria,0) + coalesce(launch_date_passed_criteria,0) + coalesce(parallel_cycles_passed_criteria, 0) + coalesce (time_to_complete_first_cycles_passed_criteria, 0) as num_metrics_passed,

        round(num_metrics_passed::float / 7, 2) as timeliness_score
    from gp_entities as gpe
        left join time_to_first_payroll_passed_criteria as time_to_first_payroll
            on gpe.payroll_legal_entity_id = time_to_first_payroll.payroll_legal_entity_id
        left join ee_time_to_onboard_passed_criteria as ee_time_to_onboard
            on gpe.payroll_legal_entity_id = ee_time_to_onboard.payroll_legal_entity_id
        left join pit_task_completion_pass_criteria as pit_task_completion
            on gpe.payroll_legal_entity_id = pit_task_completion.payroll_legal_entity_id
        left join time_to_create_ee_contracts_passed_criteria as time_to_create_contract
            on gpe.payroll_legal_entity_id = time_to_create_contract.payroll_legal_entity_id
        left join launch_date_met_pass_criteria as launch_date_met
            on gpe.payroll_legal_entity_id = launch_date_met.payroll_legal_entity_id
        left join parallel_cycles_pass_criteria as parallel_cycles
            on gpe.payroll_legal_entity_id = parallel_cycles.payroll_legal_entity_id
        left join time_to_complete_first_three_cycles_pass_criteria as time_to_complete_first_cycles
            on gpe.payroll_legal_entity_id = time_to_complete_first_cycles.payroll_legal_entity_id
    where
        gpe.onboarding_completed_date between '2025-01-01' and current_date
),

/*###############/
/### ACCURACY ###/
/###############*/

/*****************************/
/*** First Payroll Quality ***/
/*****************************/

quality_pct as (
    select
        payroll_event_id,
        contract_payroll_quality_v2,
        count(distinct contract_oid) as count_contracts,
        count(distinct contract_oid) / sum(count(distinct contract_oid)) over (partition by payroll_event_id) as quality_pct
    from analytics.rpt_payroll.rpt_payroll_quality_by_contract
    where net_pay > 0 and net_pay is not null
    group by all
),

quality_cycle as (
    select
        payroll_event_id,
        contract_payroll_quality_v2 as payroll_cycle_quality
    from quality_pct
    qualify row_number() over (partition by payroll_event_id order by quality_pct desc) = 1
),

first_payroll_quality as (
    select
        fpc.payroll_legal_entity_id,
        fpc.payroll_event_id,
        qc.payroll_cycle_quality
    from analytics.payroll.fact_payroll_cycles as fpc
        left join quality_cycle as qc
            on fpc.payroll_event_id = qc.payroll_event_id
    where
        fpc.is_first_regular_cycle = TRUE
),

first_payroll_quality_passed_criteria as (
    select
        gpe.payroll_legal_entity_id,
        fpq.payroll_cycle_quality,
        case when payroll_cycle_quality = 'perfect' then 1 else 0 end as metric_16_passed
    from gp_entities as gpe
        left join first_payroll_quality as fpq
            on gpe.payroll_legal_entity_id = fpq.payroll_legal_entity_id
),

/*********************************/
/*** Escalations due to errors ***/
/*********************************/

oshd_escalations as (
    select
        dc.organization_id,
        dc.contract_owning_legal_entity_id,
        fji.created_at as issue_created_date,
        fji.issue_key
    from analytics.jira.fact_jira_issues as fji
        left join analytics.core.dim_contracts as dc
            on fji.contract_oid = dc.contract_oid
    where
            fji.project_key = 'OSHD'
        and fji.oshd_request_type2 in ('Deel Payroll', 'Global Payroll Bugs', 'GP Onboarding Operations Log')
        and fji.customfield_16672_deel_payroll_product_line in ('Global Payroll')
        and fji.global_payroll_urgency not like '%Product Request / Feature%'
        and fji.issue_key is not null
        and fji.was_escalated = 'Escalated'
),

osh_and_entities as (
    select
        gpe.organization_id,
        contract_owning_legal_entity_id,
        issue_key
    from gp_entities as gpe
        left join oshd_escalations as oshde
            on gpe.payroll_legal_entity_id = oshde.contract_owning_legal_entity_id
    where
        oshde.issue_created_date <= gpe.onboarding_completed_date
),

entities_escalations_zd_ticket as (
    select
        organization_id::int as organization_id,
        created_at::date as ticket_created_date,
        support_case_id,
        support_root_cause,
        support_case_closed_by
    from analytics.ops.fact_ops_support_cases
    where
            support_root_cause in (select * from zendesk_tickets_root_cause)
        and domain is not null
        and is_outbound = FALSE
        and escalations > 0
),

orgs_and_zendesk_tickets as (
    select
        gpe.organization_id,
        gpe.payroll_legal_entity_id,
        zd.support_case_id
    from gp_entities as gpe
        left join entities_escalations_zd_ticket as zd
            on gpe.organization_id = zd.organization_id
    where
        zd.ticket_created_date <= gpe.onboarding_completed_date
),

union_zd_and_oshd as (
    select *
    from osh_and_entities
    union all
    select *
    from orgs_and_zendesk_tickets
),

tickets_with_escalations_agg as (
    select
        contract_owning_legal_entity_id as payroll_legal_entity_id,
        count(distinct issue_key) as number_of_tickets_with_escalations
    from union_zd_and_oshd
    group by all
),

tickets_with_escalations_passed_criteria as (
    select
        gpe.payroll_legal_entity_id,
        twea.number_of_tickets_with_escalations,
        case when twea.number_of_tickets_with_escalations > 0 then 0 else 1 end as metric_17_passed
    from gp_entities as gpe
        left join tickets_with_escalations_agg as twea
            on gpe.payroll_legal_entity_id = twea.payroll_legal_entity_id
),

/************************/
/*** Accuracy Metrics ***/
/************************/

accuracy_passed_critera as (
    select
        distinct
        gpe.organization_id,
        gpe.payroll_legal_entity_id,
        gpe.is_missing_success_plan,
        gpe.onboarding_start_date,
        gpe.onboarding_completed_date,

        -- First Payroll Quality
        first_payroll_quality.payroll_cycle_quality,
        first_payroll_quality.metric_16_passed,

        -- Escalations due to errors
        tickets_with_escalations.number_of_tickets_with_escalations,
        tickets_with_escalations.metric_17_passed


    from gp_entities as gpe
        left join first_payroll_quality_passed_criteria as first_payroll_quality
            on gpe.payroll_legal_entity_id = first_payroll_quality.payroll_legal_entity_id
        left join tickets_with_escalations_passed_criteria as tickets_with_escalations
            on gpe.payroll_legal_entity_id = tickets_with_escalations.payroll_legal_entity_id
),

thresholds as (
  -- Thresholds

  -- Understandability
  select
    '🧠 Understandability' as pillar,
    'Zendesk Tickets' as metric,
    'Avg: ' || avg_zd_tickets_per_entity::text as threshold,
    1 as pillar_order,
    1 as metric_order
  from avg_zd_tickets_created_per_entity
  union all
  select
    '🧠 Understandability' as pillar,
    'AI Conv (Not Escalated)' as metric,
    'Avg: ' || avg_ai_converstions_not_escalated_per_entity::text as threshold,
    1 as pillar_order,
    2 as metric_order
  from avg_ai_conversations_created_per_entity
  union all
  select
    '🧠 Understandability' as pillar,
    'PIT Not Completed Tasks' as metric,
    '<= 1' as threshold,
    1 as pillar_order,
    3 as metric_order
  union all
  select
    '🧠 Understandability' as pillar,
    'Drop-off (Abandonment)' as metric,
    'If success plan is cancelled' as threshold,
    1 as pillar_order,
    4 as metric_order
  union all
  select
    '🧠 Understandability' as pillar,
    'Product Feedback Tickets' as metric,
    'Avg: ' || avg_number_of_product_feedback::text as threshold,
    1 as pillar_order,
    5 as metric_order
  from avg_product_feedback_tickets
  union all

  -- Timeliness
  select
    '⏱ Timeliness' as pillar,
    'Time to First Payroll (Days)' as metric,
    '<= 14' as threshold,
    2 as pillar_order,
    1 as metric_order
  union all
  select
    '⏱ Timeliness' as pillar,
    'EE Onboarding Time (Days)' as metric,
    '<= 5' as threshold,
    2 as pillar_order,
    2 as metric_order
  union all
  select
    '⏱ Timeliness' as pillar,
    'PIT Tasks Completed' as metric,
    '5 tasks completed' as threshold,
    2 as pillar_order,
    3 as metric_order
  union all
  select
    '⏱ Timeliness' as pillar,
    'Time to Create First and Last Contract before Onboarding (Days)' as metric,
    '<= 5' as threshold,
    2 as pillar_order,
    4 as metric_order
  union all
  select
    '⏱ Timeliness' as pillar,
    'Time to Complete First 3 Cycles' as metric,
    'Avg: ' || total_avg_time_to_complete_first_three_cycles::text as threshold,
    2 as pillar_order,
    5 as metric_order
  from avg_time_per_entity
  union all
  select
    '⏱ Timeliness' as pillar,
    'Parallel Cycles Run' as metric,
    '<= 1' as threshold,
    2 as pillar_order,
    6 as metric_order
  union all
  select
    '⏱ Timeliness' as pillar,
    'Launch Date Met' as metric,
    'Onboarding completed (1st regular payroll cycle) before Expected date' as threshold,
    2 as pillar_order,
    7 as metric_order
  union all

  -- Accuracy
  select
    '✅ Accuracy' as pillar,
    'First Payroll Cycle Quality' as metric,
    'Is Perfect' as threshold,
    3 as pillar_order,
    1 as metric_order
  union all
  select
    '✅ Accuracy' as pillar,
    'Escalations due to Errors' as metric,
    '0 Escalations' as threshold,
    3 as pillar_order,
    2 as metric_order
),

final as (
    select
        distinct
        gpe.organization_id,
        gpe.payroll_legal_entity_id,
        gpe.is_missing_success_plan,
        gpe.onboarding_start_date,
        gpe.onboarding_completed_date,
        gpe.first_regular_payroll_cycle_completed_at,
        gpe.current_expected_go_live_date as expected_go_live_date,

        -- Understandability
        --Zendesk Tickets
        coalesce(zd_tickets.number_of_zendesk_tickets,0) as number_of_zendesk_tickets,
        zd_tickets.metric_1_passed as zendesk_passed_criteria,

        -- AI Conversations
        coalesce(ai_conv.number_of_ai_conversations_not_escalated,0) as number_of_ai_conversations_not_escalated,
        ai_conv.metric_3_passed as ai_conversations_passed_criteria,

        -- PIT Tasks
        coalesce(pit_tasks.number_of_basic_tasks,0) as number_of_basic_tasks,
        coalesce(pit_tasks.number_of_not_completed_tasks,0) as number_of_not_completed_tasks,
        pit_tasks.metric_5_passed as pit_tasks_passed_criteria,

        -- Abandonment
        coalesce(drop_off.metric_6_passed,1) as drop_off_passed_criteria,

        -- Product Feedback
        coalesce(product_feedback.number_of_product_feedback,0) as number_of_product_feedback,
        product_feedback.metric_8_passed as product_feedback_passed_criteria,

        zendesk_passed_criteria + ai_conversations_passed_criteria + pit_tasks_passed_criteria + drop_off_passed_criteria + product_feedback_passed_criteria as num_understandability_metrics_passed,
    round(num_understandability_metrics_passed::float / 5, 2) as understandability_score,

        -- Timeliness
        -- Time to First Payroll
        time_to_first_payroll.time_to_first_payroll,
        coalesce(time_to_first_payroll.metric_9_passed,0) as time_to_first_payroll_passed_criteria,

        -- EE Onboarding Time
        ee_time_to_onboard.days_to_onboard as ee_days_to_onboard,
        coalesce(ee_time_to_onboard.metric_10_passed,0) as ee_time_to_onboard_passed_criteria,

        -- PIT tasks Completed
        pit_task_completion.number_tasks_completed as number_pit_tasks_completed,
        coalesce(pit_task_completion.metric_11_1_passed,0) as pit_tasks_completion_passed_criteria,

        -- Time to Contracts Creation
        time_to_create_contract.contracts_created_before_onboarding_completed,
        coalesce(time_to_create_contract.metric_12_passed,0) as time_to_create_contract_passed_criteria,

        -- Launch Date Met
        launch_date_met.metric_15_passed as launch_date_passed_criteria,

        -- Parallel Cycles Run
        parallel_cycles.number_of_parallel_cycles,
        coalesce(parallel_cycles.metric_14_passed,0) as parallel_cycles_passed_criteria,

        -- Time to Complete First Three Cycles
        time_to_complete_first_cycles.avg_time_to_complete_first_three_cycles,
        coalesce(time_to_complete_first_cycles.metric_13_passed,0) as time_to_complete_first_cycles_passed_criteria,

        coalesce(time_to_first_payroll_passed_criteria,0) + coalesce(ee_time_to_onboard_passed_criteria,0) + coalesce(pit_tasks_completion_passed_criteria,0) + coalesce(time_to_create_contract_passed_criteria,0) + coalesce(launch_date_passed_criteria,0) + coalesce(parallel_cycles_passed_criteria, 0) + coalesce (time_to_complete_first_cycles_passed_criteria, 0) as num_timeliness_metrics_passed,
        round(num_timeliness_metrics_passed::float / 7, 2) as timeliness_score,

        -- Accuracy
        -- First Payroll Quality
        first_payroll_quality.payroll_cycle_quality,
        first_payroll_quality.metric_16_passed as first_payroll_quality_passed_criteria,

        -- Escalations due to errors
        tickets_with_escalations.number_of_tickets_with_escalations,
        coalesce(tickets_with_escalations.metric_17_passed,0) as escalations_due_to_errors_passed_criteria,


        coalesce(first_payroll_quality_passed_criteria,0) + coalesce(escalations_due_to_errors_passed_criteria,0) as num_accuracy_metrics_passed,
        round(num_accuracy_metrics_passed::float / 2, 2) as accuracy_score,

        -- Final score
        round((understandability_score + timeliness_score + accuracy_score)/3, 2) as quality_score,

        -- Thresholds
        thresholds.pillar,
        thresholds.metric,
        thresholds.threshold,
        thresholds.pillar_order,
        thresholds.metric_order

    from gp_entities as gpe
        left join zendesk_tickets_passed_criteria as zd_tickets
            on gpe.payroll_legal_entity_id = zd_tickets.payroll_legal_entity_id
        left join ai_conversations_passed_criteria as ai_conv
            on gpe.payroll_legal_entity_id = ai_conv.payroll_legal_entity_id
        left join pit_basic_tasks_passed_criteria as pit_tasks
            on gpe.payroll_legal_entity_id = pit_tasks.payroll_legal_entity_id
        left join entities_dropped_in_onboarding as drop_off
            on gpe.payroll_legal_entity_id = drop_off.payroll_legal_entity_id
        left join product_feedback_passed_criteria as product_feedback
            on gpe.organization_id = product_feedback.organization_id
        left join time_to_first_payroll_passed_criteria as time_to_first_payroll
            on gpe.payroll_legal_entity_id = time_to_first_payroll.payroll_legal_entity_id
        left join ee_time_to_onboard_passed_criteria as ee_time_to_onboard
            on gpe.payroll_legal_entity_id = ee_time_to_onboard.payroll_legal_entity_id
        left join pit_task_completion_pass_criteria as pit_task_completion
            on gpe.payroll_legal_entity_id = pit_task_completion.payroll_legal_entity_id
        left join time_to_create_ee_contracts_passed_criteria as time_to_create_contract
            on gpe.payroll_legal_entity_id = time_to_create_contract.payroll_legal_entity_id
        left join launch_date_met_pass_criteria as launch_date_met
            on gpe.payroll_legal_entity_id = launch_date_met.payroll_legal_entity_id
        left join parallel_cycles_pass_criteria as parallel_cycles
            on gpe.payroll_legal_entity_id = parallel_cycles.payroll_legal_entity_id
        left join time_to_complete_first_three_cycles_pass_criteria as time_to_complete_first_cycles
            on gpe.payroll_legal_entity_id = time_to_complete_first_cycles.payroll_legal_entity_id
        left join first_payroll_quality_passed_criteria as first_payroll_quality
            on gpe.payroll_legal_entity_id = first_payroll_quality.payroll_legal_entity_id
        left join tickets_with_escalations_passed_criteria as tickets_with_escalations
            on gpe.payroll_legal_entity_id = tickets_with_escalations.payroll_legal_entity_id
        cross join thresholds
    where
        gpe.onboarding_completed_date between '2025-01-01' and current_date
    )
select *
from final;;
}

  dimension: organization_id {
    group_label: "Entity Related Fields"
    type: string
    sql: ${TABLE}.organization_id ;;
  }

  dimension: payroll_legal_entity_id {
    group_label: "Entity Related Fields"
    type: string
    sql: ${TABLE}.payroll_legal_entity_id ;;
  }

  dimension: is_missing_success_plan {
    group_label: "Entity Related Fields"
    type: string
    sql: ${TABLE}.is_missing_success_plan ;;
  }

  dimension: first_regular_payroll_cycle_completed_at {
    group_label: "Entity Related Fields"
    type: date
    sql: ${TABLE}.first_regular_payroll_cycle_completed_at ;;
  }

  dimension: expected_go_live_date {
    group_label: "Entity Related Fields"
    type: date
    sql: ${TABLE}.expected_go_live_date ;;
  }

  dimension_group: onboarding_start_date {
    group_label: "Onboarding Timestamps"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.onboarding_start_date ;;
  }

  dimension_group: onboarding_completed_date {
    group_label: "Onboarding Timestamps"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.onboarding_completed_date ;;
  }

  dimension: number_of_zendesk_tickets {
    group_label: "Understandability Metrics"
    type: number
    sql: ${TABLE}.number_of_zendesk_tickets ;;
  }

  dimension: zendesk_passed_criteria {
    group_label: "Understandability Metrics"
    type: string
    sql: ${TABLE}.zendesk_passed_criteria ;;
  }

  dimension: number_of_ai_conversations_not_escalated {
    group_label: "Understandability Metrics"
    type: number
    sql: ${TABLE}.number_of_ai_conversations_not_escalated ;;
  }

  dimension: ai_conversations_passed_criteria {
    group_label: "Understandability Metrics"
    type: string
    sql: ${TABLE}.ai_conversations_passed_criteria ;;
  }

  dimension: number_of_basic_tasks {
    group_label: "Understandability Metrics"
    type: number
    sql: ${TABLE}.number_of_basic_tasks ;;
  }

  dimension: number_of_not_completed_tasks {
    group_label: "Understandability Metrics"
    type: number
    sql: ${TABLE}.number_of_not_completed_tasks ;;
  }

  dimension: pit_tasks_passed_criteria {
    group_label: "Understandability Metrics"
    type: string
    sql: ${TABLE}.pit_tasks_passed_criteria ;;
  }

  dimension: drop_off_passed_criteria {
    group_label: "Understandability Metrics"
    type: string
    sql: ${TABLE}.drop_off_passed_criteria ;;
  }

  dimension: number_of_product_feedback {
    group_label: "Understandability Metrics"
    type: number
    sql: ${TABLE}.number_of_product_feedback ;;
  }

  dimension: product_feedback_passed_criteria {
    group_label: "Understandability Metrics"
    type: string
    sql: ${TABLE}.product_feedback_passed_criteria ;;
  }

  dimension: num_understandability_metrics_passed {
    group_label: "Understandability Metrics"
    type: number
    sql: ${TABLE}.num_understandability_metrics_passed ;;
  }

  dimension: understandability_score {
    group_label: "Understandability Metrics"
    type: string
    sql: ${TABLE}.understandability_score * 100 || '%' ;;
  }

  dimension: understandability_score_buckets {
    group_label: "Understandability Metrics"
    type: string
    sql:
      case
          when ${TABLE}.understandability_score * 100 <= 20 then '1. 0–20%'
          when ${TABLE}.understandability_score * 100 <= 40 then '2. 21–40%'
          when ${TABLE}.understandability_score * 100 <= 60 then '3. 41–60%'
          when ${TABLE}.understandability_score * 100 <= 80 then '4. 61–80%'
          else '5. 81–100%'
        end
  ;;
  }

  dimension: time_to_first_payroll {
    group_label: "Timeliness Metrics"
    type: number
    sql: ${TABLE}.time_to_first_payroll ;;
  }

  dimension: time_to_first_payroll_passed_criteria {
    group_label: "Timeliness Metrics"
    type: string
    sql: ${TABLE}.time_to_first_payroll_passed_criteria ;;
  }

  dimension: ee_days_to_onboard {
    group_label: "Timeliness Metrics"
    type: number
    sql: ${TABLE}.ee_days_to_onboard ;;
  }

  dimension: ee_time_to_onboard_passed_criteria {
    group_label: "Timeliness Metrics"
    type: string
    sql: ${TABLE}.ee_time_to_onboard_passed_criteria ;;
  }

  dimension: number_pit_tasks_completed {
    group_label: "Timeliness Metrics"
    type: number
    sql: ${TABLE}.number_pit_tasks_completed ;;
  }

  dimension: pit_tasks_completion_passed_criteria {
    group_label: "Timeliness Metrics"
    type: string
    sql: ${TABLE}.pit_tasks_completion_passed_criteria ;;
  }

  dimension: days_between_first_last_contract_created {
    group_label: "Timeliness Metrics"
    type: number
    sql: ${TABLE}.days_between_first_last_contract_created ;;
  }

  dimension: time_to_create_contract_passed_criteria {
    group_label: "Timeliness Metrics"
    type: string
    sql: ${TABLE}.time_to_create_contract_passed_criteria ;;
  }

  dimension: launch_date_passed_criteria {
    group_label: "Timeliness Metrics"
    type: string
    sql: ${TABLE}.launch_date_passed_criteria ;;
  }

  dimension: number_of_parallel_cycles {
    group_label: "Timeliness Metrics"
    type: number
    sql: ${TABLE}.number_of_parallel_cycles ;;
  }

  dimension: parallel_cycles_passed_criteria {
    group_label: "Timeliness Metrics"
    type: string
    sql: ${TABLE}.parallel_cycles_passed_criteria ;;
  }

  dimension: avg_time_to_complete_first_three_cycles {
    group_label: "Timeliness Metrics"
    type: number
    sql: ${TABLE}.avg_time_to_complete_first_three_cycles ;;
    value_format_name: "decimal_1"
  }

  dimension: time_to_complete_first_cycles_passed_criteria {
    group_label: "Timeliness Metrics"
    type: string
    sql: ${TABLE}.time_to_complete_first_cycles_passed_criteria ;;
  }

  dimension: num_timeliness_metrics_passed {
    group_label: "Timeliness Metrics"
    type: number
    sql: ${TABLE}.num_timeliness_metrics_passed ;;
  }

  dimension: timeliness_score {
    group_label: "Timeliness Metrics"
    type: string
    sql: ${TABLE}.timeliness_score * 100 || '%' ;;
  }

  dimension: timeliness_score_buckets {
    group_label: "Timeliness Metrics"
    type: string
    sql:
      case
        when ${TABLE}.timeliness_score * 100 <= 20 then '1. 0–20%'
        when ${TABLE}.timeliness_score * 100 <= 40 then '2. 21–40%'
        when ${TABLE}.timeliness_score * 100 <= 60 then '3. 41–60%'
        when ${TABLE}.timeliness_score * 100 <= 80 then '4. 61–80%'
        else '5. 81–100%'
      end
  ;;
  }

  dimension: payroll_cycle_quality {
    group_label: "Accuracy Metrics"
    type: string
    sql: ${TABLE}.payroll_cycle_quality ;;
  }

  dimension: first_payroll_quality_passed_criteria {
    group_label: "Accuracy Metrics"
    type: string
    sql: ${TABLE}.first_payroll_quality_passed_criteria ;;
  }

  dimension: number_of_tickets_with_escalations {
    group_label: "Accuracy Metrics"
    type: number
    sql: ${TABLE}.number_of_tickets_with_escalations ;;
  }

  dimension: escalations_due_to_errors_passed_criteria {
    group_label: "Accuracy Metrics"
    type: string
    sql: ${TABLE}.escalations_due_to_errors_passed_criteria ;;
  }

  dimension: num_accuracy_metrics_passed {
    group_label: "Accuracy Metrics"
    type: number
    sql: ${TABLE}.num_accuracy_metrics_passed ;;
  }

  dimension: accuracy_score {
    group_label: "Accuracy Metrics"
    type: string
    sql: ${TABLE}.accuracy_score * 100 || '%' ;;
  }

  dimension: accuracy_score_bucket {
    group_label: "Accuracy Metrics"
    type: string
    sql:
    case
      when ${TABLE}.accuracy_score * 100 <= 20 then '1. 0–20%'
      when ${TABLE}.accuracy_score * 100 <= 40 then '2. 21–40%'
      when ${TABLE}.accuracy_score * 100 <= 60 then '3. 41–60%'
      when ${TABLE}.accuracy_score * 100 <= 80 then '4. 61–80%'
      else '5. 81–100%'
    end ;;
  }

  dimension: quality_score {
    group_label: "Onboarding Quality Score"
    type: string
    sql: ${TABLE}.quality_score * 100 || '%' ;;
  }

  dimension: quality_score_bucket {
    group_label: "Onboarding Quality Score"
    type: string
    sql:
      case
        when ${TABLE}.quality_score * 100 <= 20 then '1. 0–20%'
        when ${TABLE}.quality_score * 100 <= 40 then '2. 21–40%'
        when ${TABLE}.quality_score * 100 <= 60 then '3. 41–60%'
        when ${TABLE}.quality_score * 100 <= 80 then '4. 61–80%'
        else '5. 81–100%'
      end
  ;;
  }

  dimension: pillar {
    group_label: "Thresholds"
    type: string
    sql: ${TABLE}.pillar ;;
  }

  dimension: metric {
    group_label: "Thresholds"
    type: string
    sql: ${TABLE}.metric ;;
  }

  dimension: threshold {
    group_label: "Thresholds"
    type: string
    sql: ${TABLE}.threshold ;;
  }

  dimension: pillar_order {
    group_label: "Thresholds"
    type: number
    sql: ${TABLE}.pillar_order ;;
  }

  dimension: metric_order {
    group_label: "Thresholds"
    type: number
    sql: ${TABLE}.metric_order ;;
  }
}
