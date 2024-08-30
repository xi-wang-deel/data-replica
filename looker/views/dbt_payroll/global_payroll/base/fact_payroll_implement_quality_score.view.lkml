
view: fact_payroll_implement_quality_score {
  label: "Fact Payroll Implement Quality Score"
  derived_table: {
    sql: with parallel as (
      select payroll_legal_entity_id,
             min(cycle_start_date) as first_parallel_not_approved

      from DBT_PAYROLL.FACT_PAYROLL_CYCLES
      where experience_type = 'GP'
      and payroll_event_type = 'PARALLEL'
      and first_payroll_approved_at is null
      group by 1
      ),
      csat as (
      select *
      from DBT_SUCCESS.CSAT_TYPEFORM
      where ( question_category = 'Onboarding Rating' or  question_id = 'aJNqxMVmOb2F')
      ),
      handover as (
      select legal_entity_id,
             handover_file_link,
             handover_status,
             handover_outcome
      from DBT_POSTGRES_RDS.DIM_LEGAL_ENTITY
      ),
      merge_query as (
      select f.*,
             case when c.first_payroll_submitted_at is null or c.first_payroll_approved_at is null then 1 else 0 end as payroll_platform_adoption,
             case when f.was_cycle_accurate = false and has_customer_contact = false then 1 else 0 end as payroll_implement_issue,
             case when f.count_rejection >= 3 then 1 else 0 end as payroll_discovery_issue,
             case when c.has_gl_generation_error = true then 1 else 0 end as gl_implementation_issue,
             case when f.count_qa_flag >= 2 then 1 else 0 end as entity_g2n_issue,
             case when p.first_parallel_not_approved is not null then 1 else 0 end as parallel_payroll_issue,
             h.handover_file_link,
             h.handover_status,
             h.handover_outcome,
             coalesce(g.pim_1_email,g.pim_2_email) as pim_email,
             coalesce(csat_q.unique_record_id,csat_bu.unique_record_id) as csat_id
       from DBT_PAYROLL.RPT_PAYROLL_CYCLE_QUALITY_FRAMEWORK f
      left join DBT_PAYROLL.FACT_PAYROLL_CYCLES c
      on f.payroll_event_id = c.payroll_event_id
      left join DBT_PAYROLL.DIM_GP_ENTITIES gp
      on c.payroll_legal_entity_id = gp.payroll_legal_entity_id
      left join DBT_SUCCESS.GAINSIGHT_SUCCESS_PLAN g
      on TRY_CAST(g.entity_id as INTEGER) = c.payroll_legal_entity_id
      left join parallel p
      on p.payroll_legal_entity_id = f.payroll_legal_entity_id
      and p.first_parallel_not_approved <= dateadd(month, 3, gp.gp_enabled_at)
      left join csat as csat_q
        on csat_q.entity_id = f.payroll_legal_entity_id
        and csat_q.question_id = 'aJNqxMVmOb2F'
      left join csat as csat_bu
        on csat_bu.entity_id = f.payroll_legal_entity_id
        and csat_bu.question_category = 'Onboarding Rating'
      left join handover h
        on h.legal_entity_id = f.payroll_legal_entity_id
      where f.experience_type = 'GP'
      and f.is_first_cycle = true
      ),
      all_other as (
      select m.*,
             c.answer_value,
             c.profile_id as csat_submitted_profile_id,
             c.profile_email as csat_submitted_profile_email

      from merge_query m
      left join csat c
      on m.csat_id = c.unique_record_id
      ),
      csat_agg as (
      select payroll_legal_entity_id,
      legal_entity_name,
      avg(answer_value) as avg_csat_value
      from all_other
      group by 1,2
      ),
      final as (
      select a.*,
             c.avg_csat_value
      from all_other a
      left join csat_agg c
      on a.payroll_legal_entity_id = c.payroll_legal_entity_id
      )
      select *
      from final      ;;
  }

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
  }

  dimension_group: cycle_start {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CYCLE_START_DATE" ;;
  }

  dimension_group: cycle_end {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CYCLE_END_DATE" ;;
  }

  dimension: experience_type {
    type: string
    sql: ${TABLE}."EXPERIENCE_TYPE" ;;
  }

  dimension: is_embedded_payroll_cycle {
    type: yesno
    sql: ${TABLE}."IS_EMBEDDED_PAYROLL_CYCLE" ;;
  }

  dimension: was_cycle_perfect {
    type: yesno
    sql: ${TABLE}."WAS_CYCLE_PERFECT" ;;
  }

  dimension: cycle_quality {
    type: string
    sql: ${TABLE}."CYCLE_QUALITY" ;;
  }

  dimension: was_payment_ontime {
    type: yesno
    sql: ${TABLE}."WAS_PAYMENT_ONTIME" ;;
  }

  dimension: payment_status {
    type: string
    sql: ${TABLE}."PAYMENT_STATUS" ;;
  }

  dimension_group: payment_date_1 {
    type: time
    sql: ${TABLE}."PAYMENT_DATE_1" ;;
  }

  dimension_group: expected_pay_date {
    type: time
    sql: ${TABLE}."EXPECTED_PAY_DATE" ;;
  }

  dimension: has_payment_calendar {
    type: yesno
    sql: ${TABLE}."HAS_PAYMENT_CALENDAR" ;;
  }

  dimension: was_cycle_ontime {
    type: yesno
    sql: ${TABLE}."WAS_CYCLE_ONTIME" ;;
  }

  dimension: was_cycle_accurate {
    type: yesno
    sql: ${TABLE}."WAS_CYCLE_ACCURATE" ;;
  }

  dimension: is_single_g2n_upload {
    type: yesno
    sql: ${TABLE}."IS_SINGLE_G2N_UPLOAD" ;;
  }

  dimension: has_customer_contact {
    type: yesno
    sql: ${TABLE}."HAS_CUSTOMER_CONTACT" ;;
  }

  dimension: count_g2n {
    type: number
    sql: ${TABLE}."COUNT_G2N" ;;
  }

  dimension: count_block_errors_g2n {
    type: number
    sql: ${TABLE}."COUNT_BLOCK_ERRORS_G2N" ;;
  }

  dimension: count_deleted_g2n {
    type: number
    sql: ${TABLE}."COUNT_DELETED_G2N" ;;
  }

  dimension: count_payslips {
    type: number
    sql: ${TABLE}."COUNT_PAYSLIPS" ;;
  }

  dimension: count_payslips_published_on_time {
    type: number
    sql: ${TABLE}."COUNT_PAYSLIPS_PUBLISHED_ON_TIME" ;;
  }

  dimension: total_payroll_packages {
    type: number
    sql: ${TABLE}."TOTAL_PAYROLL_PACKAGES" ;;
  }

  dimension: count_corrected_payroll_packages {
    type: number
    sql: ${TABLE}."COUNT_CORRECTED_PAYROLL_PACKAGES" ;;
  }

  dimension: was_rejected {
    type: yesno
    sql: ${TABLE}."WAS_REJECTED" ;;
  }

  dimension: was_rejected_by_client {
    type: yesno
    sql: ${TABLE}."WAS_REJECTED_BY_CLIENT" ;;
  }

  dimension: count_rejection {
    type: number
    sql: ${TABLE}."COUNT_REJECTION" ;;
  }

  dimension: rejected_by_name {
    type: string
    sql: ${TABLE}."REJECTED_BY_NAME" ;;
  }

  dimension: rejected_by_job_title {
    type: string
    sql: ${TABLE}."REJECTED_BY_JOB_TITLE" ;;
  }

  dimension: g2n_total_employees {
    type: number
    sql: ${TABLE}."G2N_TOTAL_EMPLOYEES" ;;
  }

  dimension: count_qa_flag {
    type: number
    sql: ${TABLE}."COUNT_QA_FLAG" ;;
  }

  dimension: entity_tenure_days {
    type: number
    sql: ${TABLE}."ENTITY_TENURE_DAYS" ;;
  }

  dimension: days_to_process_payroll {
    type: number
    sql: ${TABLE}."DAYS_TO_PROCESS_PAYROLL" ;;
  }

  dimension: key_driver {
    type: string
    sql: ${TABLE}."KEY_DRIVER" ;;
  }

  dimension: ontime_status {
    type: string
    sql: ${TABLE}."ONTIME_STATUS" ;;
  }

  dimension: payroll_submitted_status {
    type: string
    sql: ${TABLE}."PAYROLL_SUBMITTED_STATUS" ;;
  }

  dimension: prm_uploaded_status {
    type: string
    sql: ${TABLE}."PRM_UPLOADED_STATUS" ;;
  }

  dimension: payroll_published_status {
    type: string
    sql: ${TABLE}."PAYROLL_PUBLISHED_STATUS" ;;
  }

  dimension: payroll_approval_status {
    type: string
    sql: ${TABLE}."PAYROLL_APPROVAL_STATUS" ;;
  }

  dimension: g2n_status {
    type: string
    sql: ${TABLE}."G2N_STATUS" ;;
  }

  dimension: rejection_status {
    type: string
    sql: ${TABLE}."REJECTION_STATUS" ;;
  }

  dimension: accuracy_status {
    type: string
    sql: ${TABLE}."ACCURACY_STATUS" ;;
  }

  dimension: customer_contact_topic {
    type: string
    sql: ${TABLE}."CUSTOMER_CONTACT_TOPIC" ;;
  }

  dimension: contacted_root_cause {
    type: string
    sql: ${TABLE}."CONTACTED_ROOT_CAUSE" ;;
  }

  dimension: contacted_general_inquiry {
    type: string
    sql: ${TABLE}."CONTACTED_GENERAL_INQUIRY" ;;
  }

  dimension: qa_type {
    type: string
    sql: ${TABLE}."QA_TYPE" ;;
  }

  dimension: flag_type {
    type: string
    sql: ${TABLE}."FLAG_TYPE" ;;
  }

  dimension: cycle_order {
    type: number
    sql: ${TABLE}."CYCLE_ORDER" ;;
  }

  dimension: imperfect_level {
    type: number
    sql: ${TABLE}."IMPERFECT_LEVEL" ;;
  }

  dimension: driven_by {
    type: string
    sql: ${TABLE}."DRIVEN_BY" ;;
  }

  dimension: task_template_id {
    type: number
    sql: ${TABLE}."TASK_TEMPLATE_ID" ;;
  }

  dimension: completed_by_email {
    type: string
    sql: ${TABLE}."COMPLETED_BY_EMAIL" ;;
  }

  dimension: completed_by_name {
    type: string
    sql: ${TABLE}."COMPLETED_BY_NAME" ;;
  }

  dimension: completed_by_title {
    type: string
    sql: ${TABLE}."COMPLETED_BY_TITLE" ;;
  }

  dimension: is_entity_mature {
    type: yesno
    sql: ${TABLE}."IS_ENTITY_MATURE" ;;
  }

  dimension: is_first_cycle {
    type: yesno
    sql: ${TABLE}."IS_FIRST_CYCLE" ;;
  }

  dimension: payroll_platform_adoption {
    type: number
    group_label: "Implementation Quality Score"
    sql: ${TABLE}."PAYROLL_PLATFORM_ADOPTION" ;;
  }

  dimension: payroll_implement_issue {
    type: number
    group_label: "Implementation Quality Score"
    sql: ${TABLE}."PAYROLL_IMPLEMENT_ISSUE" ;;
  }

  dimension: payroll_discovery_issue {
    type: number
    group_label: "Implementation Quality Score"
    sql: ${TABLE}."PAYROLL_DISCOVERY_ISSUE" ;;
  }

  dimension: gl_implementation_issue {
    type: number
    group_label: "Implementation Quality Score"
    sql: ${TABLE}."GL_IMPLEMENTATION_ISSUE" ;;
  }

  dimension: entity_g2n_issue {
    type: number
    group_label: "Implementation Quality Score"
    sql: ${TABLE}."ENTITY_G2N_ISSUE" ;;
  }

  dimension: parallel_payroll_issue {
    type: number
    group_label: "Implementation Quality Score"
    sql: ${TABLE}."PARALLEL_PAYROLL_ISSUE" ;;
  }

  dimension: pim_email {
    type: string
    sql: ${TABLE}."PIM_EMAIL" ;;
  }

  dimension: csat_submitted_profile_id {
    type: string
    sql: ${TABLE}."CSAT_SUBMITTED_PROFILE_ID" ;;
  }

  dimension: csat_submitted_profile_email {
    type: string
    sql: ${TABLE}."CSAT_SUBMITTED_PROFILE_EMAIL" ;;
  }


  set: detail {
    fields: [
        payroll_event_id,
  payroll_legal_entity_id,
  legal_entity_name,
  cycle_start_date,
  cycle_end_date,
  payroll_platform_adoption,
  payroll_implement_issue,
  payroll_discovery_issue,
  gl_implementation_issue,
  entity_g2n_issue,
  parallel_payroll_issue,
  pim_email
    ]
  }

  dimension: implementation_quality_score  {
    type:  number
    group_label: "Implementation Quality Score"
    sql:  ${entity_g2n_issue}+${gl_implementation_issue}+${parallel_payroll_issue}+${payroll_discovery_issue}+${payroll_implement_issue}+${payroll_platform_adoption};;
  }

  dimension: avg_csat_value {
    type:  number
    group_label: "Implementation Quality Score"
    description: "The average of all CSAT values of a specific legal entity"
    sql: ${TABLE}.avg_csat_value ;;
  }

  dimension: implementation_quality {
    type: string
    group_label: "Implementation Quality Score"
    sql: case
    when ${fact_payroll_implement_quality_score.implementation_quality_score} >= 2 and ${avg_csat_value} < 4 then 'Potential Issues'
    else 'Successful'
    end;;
    description: "The implementation quality category before the handover, an implementation will only get a handover audit if the quality is Potential Issues"
  }

  dimension: handover_file_link {
    type: string
    sql: ${TABLE}.handover_file_link ;;
    description: "Link to the audit file in the Deel app when we audit a GP implementation"
  }

  dimension: handover_status {
    type: string
    sql: ${TABLE}.handover_status ;;
    description: "The status of when we execute audit for GP implementation"
  }

  dimension: handover_outcome {
    type: string
    sql: ${TABLE}.handover_outcome ;;
    description: "The outcome of when we execute audit for GP implementation. E.g, Successful or Unsuccessful"
  }

  dimension: final_implementation_quality {
    type: string
    group_label: "Implementation Quality Score"
    description: "The final implementation status based on quality and the implementation audit"
    sql: case
          when ${fact_payroll_implement_quality_score.implementation_quality} = 'Successful' and handover_outcome is null then 'Successful'
          when ${fact_payroll_implement_quality_score.implementation_quality} = 'Successful' and handover_outcome = 'Successful' then 'Successful'
          when ${fact_payroll_implement_quality_score.implementation_quality} = 'Successful' and handover_outcome = 'Unsuccessful' then 'Unsuccessful'
          when ${fact_payroll_implement_quality_score.implementation_quality} = 'Potential Issues' and handover_outcome = 'Successful' then 'Successful'
          when ${fact_payroll_implement_quality_score.implementation_quality} = 'Potential Issues' and handover_outcome = 'Unsuccessful' then 'Unsuccessful'
          when ${fact_payroll_implement_quality_score.implementation_quality} = 'Potential Issues' and handover_outcome is null then null
          else null
          end
           ;;
  }

  measure: count_entities {
    type: count_distinct
    group_label: "Implementation Quality Metrics"
    sql: ${payroll_legal_entity_id} ;;
    drill_fields: [detail*]
  }

  measure: count_successful_implementation {
    type: count_distinct
    group_label: "Implementation Quality Metrics"
    sql: ${payroll_legal_entity_id} ;;
    drill_fields: [detail*]
    filters: [implementation_quality: "Successful"]
  }

  measure: count_potential_issues_implementation {
    type: count_distinct
    group_label: "Implementation Quality Metrics"
    sql: ${payroll_legal_entity_id} ;;
    drill_fields: [detail*]
    filters: [implementation_quality: "Potential Issues"]
  }

  measure: successful_implementation_rate {
    type: number
    value_format_name: percent_2
    group_label: "Implementation Quality Metrics"
    sql: ${count_successful_implementation}/${count_entities} ;;
  }

  measure: potential_issues_implementation_rate {
    type: number
    value_format_name: percent_2
    group_label: "Implementation Quality Metrics"
    sql: ${count_potential_issues_implementation}/${count_entities} ;;
  }

  measure: csat_rating_value {
    type: average
    value_format: "0.##"
    group_label: "Implementation Quality Metrics"
    sql: ${TABLE}."ANSWER_VALUE" ;;
    drill_fields: [  legal_entity_name,
  cycle_start_date,
  cycle_end_date,
  payroll_platform_adoption,
  payroll_implement_issue,
  payroll_discovery_issue,
  gl_implementation_issue,
  entity_g2n_issue,
  parallel_payroll_issue,
  pim_email,
  csat_rating_value,
  csat_submitted_profile_email
]

}
}
