view: derived_lifecycle_quality_framework_unaggregated {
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
        coalesce(sp.is_cancelled,0) as is_success_plan_cancelled,
        sp.cancelled_date as success_plan_cancellation_date,
        gpe.first_regular_payroll_cycle_completed_at::date <= current_date as is_onboarding_completed,
        sp.current_expected_go_live_date,
        coalesce(gpe.first_regular_payroll_cycle_completed_at, sp.current_expected_go_live_date) as onboarding_completed_date,
        case when sp.entity_id is null then 1 else 0 end as is_missing_success_plan,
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
        and gpe.payroll_legal_entity_id != 389152 -- Removing because it's causing duplicates
),

-- Data for Understandability Metrics

-- Root cause master list: https://docs.google.com/spreadsheets/d/1LcRrGh5In8R2-qssFA3M5f5Io9TYb6xpOkCae7sYO5M/edit?gid=0#gid=0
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

orgs_and_zd_tickets as (
    select
        gpe.organization_id,
        gpe.payroll_legal_entity_id,
        zd.created_at::date as zendesk_ticket_created_at,
        zd.support_case_id,
        zd.root_ticket_id,
        zd.support_root_cause,
        zd.ai_ticket_issue_summary,
        zd.support_case_closed_by
    from gp_entities as gpe
        left join analytics.ops.fact_ops_support_cases as zd
            on gpe.organization_id = zd.organization_id::int
    where
            zd.created_at::date <= gpe.onboarding_completed_date
        and zd.support_root_cause in (select * from zendesk_tickets_root_cause)
        and zd.domain is not null
        and zd.is_outbound = FALSE
),

-- AI Conversations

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

-- Missed steps

entities_with_contracts as (
    select
        gpe.payroll_legal_entity_id,
        count(distinct dgem.contract_oid) as number_of_contracts
    from analytics.payroll.dim_gp_entities as gpe
        left join analytics.payroll.dim_gp_employments as dgem
            on gpe.payroll_legal_entity_id = dgem.payroll_legal_entity_id
    group by all
),

pit_basic_tasks as (
    select
        ewc.payroll_legal_entity_id,
        feit.implementation_task_id,
        feit.task_type,
        feit.task_status,
        feit.task_due_at,
        feit.task_completed_at,
        feit.task_leadtime_hours
    from entities_with_contracts as ewc
        left join analytics.payroll.fact_entity_implementation_tasks as feit
            on ewc.payroll_legal_entity_id = feit.legal_entity_id
),

entities_pit_basic_tasks as (
    select
        ewx.payroll_legal_entity_id,
        ewx.number_of_contracts,
        pbt.implementation_task_id,
        pbt.task_type,
        pbt.task_status,
        pbt.task_due_at,
        pbt.task_completed_at,
        pbt.task_leadtime_hours
    from entities_with_contracts as ewx
        left join pit_basic_tasks as pbt
            on ewx.payroll_legal_entity_id = pbt.payroll_legal_entity_id
),

--Join Data
final as (
    select
        gpe.*,
        zd.zendesk_ticket_created_at,
        zd.support_case_id,
        zd.root_ticket_id,
        zd.support_root_cause,
        zd.ai_ticket_issue_summary,
        zd.support_case_closed_by,
        ai_conv.conversation_id,
        ai_conv.user_type,
        ai_conv.profile_type,
        ai_conv.user_category,
        ai_conv.channel,
        ai_conv.chat_support_conversation_status,
        ai_conv.ticket_ids,
        ai_conv.question,
        ai_conv.answer,
        ai_conv.zd_root_cause,
        pbt.number_of_contracts,
        pbt.implementation_task_id,
        pbt.task_type,
        pbt.task_status,
        pbt.task_due_at,
        pbt.task_completed_at,
        pbt.task_leadtime_hours
    from gp_entities as gpe
        left join orgs_and_zd_tickets as zd
            on gpe.payroll_legal_entity_id = zd.payroll_legal_entity_id
        left join ai_conversations as ai_conv
            on gpe.payroll_legal_entity_id = ai_conv.payroll_legal_entity_id
        left join entities_pit_basic_tasks as pbt
            on gpe.payroll_legal_entity_id = pbt.payroll_legal_entity_id
    order by gpe.payroll_legal_entity_id
)
select *
from final ;;
}

##################
#---DIMENSIONS---#
##################

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
   group_label: "Entity Related Fields"
  }

  dimension: payroll_legal_entity_id {
    type: string
    sql: ${TABLE}.payroll_legal_entity_id ;;
    group_label: "Entity Related Fields"
  }

  dimension: entity_created_date {
    type: date
    sql: ${TABLE}.entity_created_date ;;
    group_label: "Entity Related Fields"
  }

  dimension: onboarding_start_date {
    type: date
    sql: ${TABLE}.onboarding_start_date ;;
    group_label: "Entity Related Fields"
  }

  dimension: onboarding_completed_date {
    type: date
    sql: ${TABLE}.onboarding_completed_date ;;
    group_label: "Entity Related Fields"
  }

  dimension: current_expected_go_live_date {
    type: date
    sql: ${TABLE}.current_expected_go_live_date ;;
    group_label: "Entity Related Fields"
  }

  dimension: gp_enabled_at {
    type: date
    sql: ${TABLE}.gp_enabled_at ;;
    group_label: "Entity Related Fields"
  }

  dimension: success_plan_cancellation_date {
    type: date
    sql: ${TABLE}.success_plan_cancellation_date ;;
    group_label: "Entity Related Fields"
  }

  dimension: first_regular_payroll_cycle_completed_at {
    type: date
    sql: ${TABLE}.first_regular_payroll_cycle_completed_at ;;
    group_label: "Entity Related Fields"
  }

  dimension: first_parallel_payroll_cycle_completed_at {
    type: date
    sql: ${TABLE}.first_parallel_payroll_cycle_completed_at ;;
    group_label: "Entity Related Fields"
  }

  dimension: zendesk_ticket_created_at {
    type: date
    sql: ${TABLE}.zendesk_ticket_created_at ;;
    group_label: "Understandability Metrics"
  }

  dimension: task_due_at {
    type: date
    sql: ${TABLE}.task_due_at ;;
    group_label: "Understandability Metrics"
    label: "PIT Basic Task Due At"
  }

  dimension: task_completed_at {
    type: date
    sql: ${TABLE}.task_completed_at ;;
    group_label: "Understandability Metrics"
    label: "PIT Basic Task Completed At"
  }

  dimension: is_onboarding_completed {
    type: string
    sql: ${TABLE}.is_onboarding_completed ;;
    group_label: "Entity Related Fields"
  }

  dimension: is_missing_success_plan {
    type: string
    sql: ${TABLE}.is_missing_success_plan ;;
    group_label: "Entity Related Fields"
  }

  dimension: is_success_plan_cancelled {
    type: string
    sql: ${TABLE}.is_success_plan_cancelled ;;
    group_label: "Entity Related Fields"
  }

  dimension: is_first_regular_payroll_cycle_approved_and_completed {
    type: string
    sql: ${TABLE}.is_first_regular_payroll_cycle_approved_and_completed ;;
    group_label: "Entity Related Fields"
  }

  dimension: is_first_parallel_payroll_cycle_approved_and_completed {
    type: string
    sql: ${TABLE}.is_first_parallel_payroll_cycle_approved_and_completed ;;
    group_label: "Entity Related Fields"
  }

  dimension: success_plan_status {
    type: string
    sql: ${TABLE}.success_plan_status ;;
    group_label: "Entity Related Fields"
  }

  dimension: support_case_id {
    type: string
    sql: ${TABLE}.support_case_id ;;
    group_label: "Understandability Metrics"
  }

  dimension: root_ticket_id {
    type: string
    sql: ${TABLE}.root_ticket_id ;;
    group_label: "Understandability Metrics"
  }

  dimension: support_root_cause {
    type: string
    sql: ${TABLE}.support_root_cause ;;
    group_label: "Understandability Metrics"
  }

  dimension: ai_ticket_issue_summary {
    type: string
    sql: ${TABLE}.ai_ticket_issue_summary ;;
    group_label: "Understandability Metrics"
  }

  dimension: support_case_closed_by {
    type: string
    sql: ${TABLE}.support_case_closed_by ;;
    group_label: "Understandability Metrics"
  }

  dimension: conversation_id {
    type: string
    sql: ${TABLE}.conversation_id ;;
    group_label: "Understandability Metrics"
    label: "AI Conversation ID"
  }

  dimension: user_type {
    type: string
    sql: ${TABLE}.user_type ;;
    group_label: "Understandability Metrics"
    label: "AI Conversation User Type"
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    group_label: "Understandability Metrics"
    label: "AI Conversation Profile Type"
  }

  dimension: user_category {
    type: string
    sql: ${TABLE}.user_category ;;
    group_label: "Understandability Metrics"
    label: "AI Conversation User Category"
  }

  dimension: channel {
    type: string
    sql: ${TABLE}.channel ;;
    group_label: "Understandability Metrics"
    label: "AI Conversation Channel"
  }

  dimension: chat_support_conversation_status {
    type: string
    sql: ${TABLE}.chat_support_conversation_status ;;
    group_label: "Understandability Metrics"
    label: "AI Conversation Chat Support Conversation Status"
  }

  dimension: ticket_ids {
    type: string
    sql: ${TABLE}.ticket_ids ;;
    group_label: "Understandability Metrics"
    label: "AI Conversation Ticket IDs"
  }

  dimension: question {
    type: string
    sql: ${TABLE}.question ;;
    group_label: "Understandability Metrics"
    label: "AI Conversation Question"
  }

  dimension: answer {
    type: string
    sql: ${TABLE}.answer ;;
    group_label: "Understandability Metrics"
    label: "AI Conversation Answer"
  }

  dimension: ai_zd_root_cause {
    type: string
    sql: ${TABLE}.zd_root_cause ;;
    group_label: "Understandability Metrics"
    label: "AI Conversation ZD Root Cause"
  }

  dimension: number_of_contracts {
    type: number
    sql: ${TABLE}.number_of_contracts ;;
    group_label: "Understandability Metrics"
    label: "Entity Number of Contracts"
  }

  dimension: implementation_task_id {
    type: string
    sql: ${TABLE}.implementation_task_id ;;
    group_label: "Understandability Metrics"
    label: "PIT Basic Task Id"
  }

  dimension: task_type {
    type: string
    sql: ${TABLE}.task_type ;;
    group_label: "Understandability Metrics"
    label: "PIT Basic Task Type"
  }

  dimension: task_status {
    type: string
    sql: ${TABLE}.task_status ;;
    group_label: "Understandability Metrics"
    label: "PIT Basic Task Status"
  }

  dimension: task_leadtime_hours {
    type: number
    sql: ${TABLE}.task_leadtime_hours ;;
    group_label: "Understandability Metrics"
    label: "PIT Basic Leadtime (Hours)"
  }
}
