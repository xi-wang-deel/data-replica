view: rpt_payroll_cycle_quality_framework {
  label: "payroll"
  sql_table_name:
    -- if dev -- dev_analytics.rpt_payroll.rpt_payroll_cycle_quality_framework
    -- if prod -- analytics.rpt_payroll.rpt_payroll_cycle_quality_framework
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:12/21/2023;;
## Updated date:12/21/23;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      payroll_event_id,
      payroll_legal_entity_id,
      cycle_start_date,
      cycle_end_date,
      cycle_quality,
      key_driver,
      payroll_submitted_status,
      prm_uploaded_status,
      payroll_published_status,
      payroll_approval_status,
      was_cycle_ontime,
      g2n_status,
      rejection_status,
      payment_status,
      accuracy_status,
      customer_contact_topic,
      was_rejected,
      is_single_g2n_upload,
      was_payment_ontime,
      was_cycle_accurate,
      has_customer_contact,
      count_payslips,
      count_payslips_published_on_time,
      count_g2n,
      total_employees
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Unique key"
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: ""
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
    datatype: datetime
    sql: ${TABLE}.cycle_start_date ;;
    description: "Start date of payroll cycle"
  }

  dimension_group: cycle_end {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    sql: ${TABLE}.cycle_end_date ;;
    description: "End date of payroll cycle"
  }


  dimension_group: payment_timestamp {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    sql: ${TABLE}.payment_date_1 ;;
    description: "The date employees in the payroll cycle got paid"
  }

  dimension: is_embedded_payroll_cycle {
    type: yesno
    sql: ${TABLE}.is_embedded_payroll_cycle ;;
    description: "Boolean field indicates whether the payroll cycle is an embedded payroll cycle"

  }

  dimension: was_cycle_accurate {
    type: yesno
    sql: ${TABLE}."WAS_CYCLE_ACCURATE" ;;
    description: "Boolean field indicates whether the payroll cycle was accurate, meaning no deleted payslips and no adjusted items after published"

  }

  dimension: was_rejected {
    type: yesno
    sql: ${TABLE}."WAS_REJECTED" ;;
    description: "Boolean field indicates whether the payroll cycle was rejected"
  }

  dimension: was_rejected_by_client {
    type: yesno
    sql: ${TABLE}."WAS_REJECTED_BY_CLIENT" ;;
    description: "Boolean field indicates whether the payroll cycle was rejected by client"

  }

  dimension: has_customer_contact {
    type: yesno
    sql: ${TABLE}."HAS_CUSTOMER_CONTACT" ;;
    description: "Boolean field indicates whether the payroll cycle has customer contact regarding an issue"
  }

  dimension: was_cycle_ontime {
    type: yesno
    sql: ${TABLE}.was_cycle_ontime ;;
    description: "Boolean field indicates whether the payroll cycle only was ontime"
  }

  dimension: is_single_g2n_upload {
    type: yesno
    sql: ${TABLE}."IS_SINGLE_G2N_UPLOAD" ;;
    description: "Boolean field indicates whether the payroll cycle only has a single g2n upload"

  }

  dimension: key_driver {
    type: string
    sql: ${TABLE}.key_driver ;;
    description: "Concatenation of reasons why the payroll cycle was imperfect"
  }

  dimension: imperfect_level {
    type: string
    sql: ${TABLE}.imperfect_level ;;
    description: "The level of their imperfection (ranging from 0 to 6)"
  }


  dimension: cycle_quality {
    type: string
    sql: ${TABLE}.cycle_quality ;;
    description: "Categorize each cycles into their quality segment"
  }

  dimension: payment_status {
    type: string
    sql: ${TABLE}.payment_status ;;
    description: "Status of the cycle's payment"
  }

  dimension: was_cycle_perfect {
    type: string
    sql: ${TABLE}.was_cycle_perfect ;;
    description: "Boolean field indicates whether the payroll cycle was perfect with logic from dbt model"
  }

  dimension: has_payment_calendar {
    type: yesno
    sql: ${TABLE}.has_payment_calendar ;;
    description: "Boolean field indicates whether the payroll cycle has payment calendar configured"
  }

  dimension: was_payment_ontime {
    type: yesno
    sql: ${TABLE}.was_payment_ontime ;;
    description: "Boolean field indicates whether the payroll cycle paid employees ontime"
  }

  dimension: payroll_submitted_status {
    type: string
    sql: ${TABLE}.payroll_submitted_status ;;
    description: "The status of client submitting their payroll, this is the first step in payroll processing flow"
  }

  dimension: prm_uploaded_status {
    type: string
    sql: ${TABLE}.prm_uploaded_status ;;
    description: "The status of prm uploading payroll, this is the second step in payroll processing flow"
  }

  dimension: payroll_published_status {
    type: string
    sql: ${TABLE}.payroll_published_status ;;
    description: "The status of payroll publishing, this is the third step in payroll processing flow"
  }

  dimension: payroll_approval_status {
    type: string
    sql: ${TABLE}.payroll_approval_status ;;
    description: "The status of payroll approval, this is the fourth step in payroll processing flow"
  }

  dimension: ontime_status {
    type: string
    sql: ${TABLE}.ontime_status ;;
    description: "The timely status of a payroll cycle"
  }

  dimension: g2n_status {
    type: string
    sql: ${TABLE}.g2n_status ;;
    description: "The status of g2n upload by payroll cycles"
  }

  dimension: accuracy_status {
    type: string
    sql: ${TABLE}.accuracy_status ;;
    description: "The rejection status of a payroll cycle"
  }

  dimension: customer_contact_topic {
    type: string
    sql: ${TABLE}.customer_contact_topic ;;
    description: "Custom domain of the Zendesk ticket"
  }

  dimension: contacted_root_cause {
    type: string
    sql: ${TABLE}.contacted_root_cause ;;
    description: "Last chatload root cause of the cycle's Zendesk tickets"
  }

  dimension: was_perfect_cycle {
    type: yesno
    sql:
      iff(
        ${was_cycle_accurate} = true
        and ${was_cycle_ontime} = true
        and ${was_rejected} = false
        and ${is_single_g2n_upload} = true
        and ${was_payment_ontime} = true
        and ${has_customer_contact} = false, true, false);;
  }

  dimension: rejection_status {
    type: string
    sql: ${TABLE}.rejection_status ;;
    description: "The rejection status of a payroll cycle"
  }

  dimension: qa_type {
    type: string
    sql: ${TABLE}.qa_type ;;
    description: "Type of the QA, e.g, gp_g2n, gp_invoicing"
  }

  dimension: flag_type {
    type: string
    sql: ${TABLE}.qa_type ;;
    description: "Flag/alerts of the QA"
  }

  dimension: experience_type {
    type: string
    sql: ${TABLE}.experience_type ;;
    description: "Experience type of the payroll cycle, e.g. GP, PEO, EOR."
  }

  dimension: driven_by {
    type: string
    sql: ${TABLE}.driven_by ;;
    description: "Department or person that drives the key reason of the imperfect cycle"
  }

  dimension: completed_by {
    type: string
    sql: ${TABLE}.completed_by ;;
    description: "User id of the Deel employee that completed the last task of the cycle"
  }

  dimension: completed_by_name {
    type: string
    sql: ${TABLE}.completed_by_name ;;
    description: "Name of the Deel employee who completed the last task of the cycle"
  }

  dimension: completed_by_email {
    type: string
    sql: ${TABLE}.completed_by_email ;;
    description: "Email of the Deel employee who completed the last task of the cycle"
  }

  dimension: completed_by_title {
    type: string
    sql: ${TABLE}.completed_by_title ;;
    description: "Job title of the Deel employee who completed the last task of the cycle"
  }

  dimension: task_template_id {
    type: string
    sql: ${TABLE}.task_template_id ;;
    description: "The ID of the last task that was manually completed of the cycle"
  }

  dimension: cycle_order {
    type: string
    sql: ${TABLE}.cycle_order ;;
    description: "The order of the cycle per entity, for example, 1 refer to the entity's first order"
  }

  dimension: is_entity_mature {
    type: yesno
    sql: ${TABLE}.is_entity_mature ;;
    description: "Boolean field indicates whether the entity is mature, meaning they have at least 3 or more cycles"
  }

  dimension: is_first_cycle {
    type: yesno
    sql: ${TABLE}.is_first_cycle ;;
    description: "Boolean field indicates the first cycle for the entity"
  }


#}

##################
#----MEASURES----#
##################

#{

  measure: count_payroll_cycles {
    hidden: no
    type: count_distinct
    sql:  ${TABLE}.payroll_event_id;;
    drill_fields: [detail*]
  }

  measure: count_payslips {
    type: sum
    sql: ${TABLE}.count_payslips ;;
    group_label: "Payroll Quality Metrics"
    description: "Total count of payslips"
  }

  measure: count_payslips_published_on_time {
    type: sum
    sql: ${TABLE}.count_payslips_published_on_time ;;
    group_label: "Payroll Quality Metrics"
    description: "Count of payslips published on-time"
  }

  measure: entity_tenure_days {
    type: sum
    sql: ${TABLE}.entity_tenure_days ;;
    group_label: "Entity Metrics"
    description: ""
  }

  measure: total_payroll_packages {
    type: sum
    sql: ${TABLE}.total_payroll_packages ;;
    group_label: "Payroll Quality Metrics"
    description: ""
  }

  measure: total_employees {
    type: sum
    sql: ${TABLE}.g2n_total_employees ;;
    group_label: "Payroll Quality Metrics"
    description: "Active employees in each payroll cycle"
  }

  measure: count_corrected_payroll_packages {
    type: sum
    sql: ${TABLE}.count_corrected_payroll_packages ;;
    group_label: "Payroll Quality Metrics"
    description: ""
  }

  measure: days_to_process_payroll {
    type: sum
    sql: ${TABLE}.days_to_process_payroll ;;
    group_label: "Payroll Quality Metrics"
    description: ""
  }

  measure: count_g2n {
    type: sum
    sql: ${TABLE}.count_g2n ;;
    group_label: "Payroll Quality Metrics"
    description: "count of total g2n reports"
  }

  measure: avg_g2n_count {
    type: average
    value_format: "0.00"
    sql: ${TABLE}.count_g2n ;;
    group_label: "Payroll Quality Metrics"
    description: "avg g2n reports generated"
  }


  measure: count_rejection {
    type: sum
    sql: ${TABLE}.count_rejection ;;
    group_label: "Payroll Quality Metrics"
    description: "count of payroll rejections"
  }

  measure: count_block_errors_g2n {
    type: sum
    sql: ${TABLE}.count_block_errors_g2n ;;
    group_label: "Payroll Quality Metrics"
    description: "count of g2n reports with blocking errors"
  }

  measure: count_deleted_g2n {
    type: sum
    sql: ${TABLE}.count_deleted_g2n ;;
    group_label: "Payroll Quality Metrics"
    description: "count of deleted g2n reports"
  }

  measure: count_qa_flag {
    type: sum
    sql: ${TABLE}.count_qa_flag ;;
    group_label: "Internal Experience Metrics"
    description: ""
  }

  measure: count_cycles {
    type: count_distinct
    sql: ${payroll_event_id} ;;
  }

  measure: count_perfect_cycles {
    type: count_distinct
    filters: [was_perfect_cycle: "yes"]
    sql: ${payroll_event_id} ;;
    description: "Count of perfect cycles: accurate, on-time, w/o customer contact"
    group_label: "Payroll Quality Metrics"
  }

  measure: count_bad_cycles {
    type: count_distinct
    filters: [cycle_quality: "bad"]
    sql: ${payroll_event_id} ;;
    description: "Distinct count of bad cycles"
    group_label: "Payroll Quality Metrics"
  }

  measure: count_satisfactory_cycles {
    type: count_distinct
    filters: [cycle_quality: "satisfactory"]
    sql: ${payroll_event_id} ;;
    description: "Distinct count of satisfactory cycles"
    group_label: "Payroll Quality Metrics"
  }


  measure: count_cycles_ontime {
    type: count_distinct
    sql: ${payroll_event_id} ;;
    filters: [was_cycle_ontime: "yes"]
    description: "Count of Cycles with zero payslips published late"
    group_label: "Payroll Quality Metrics"
  }

  measure: count_cycles_accurate {
    type: count_distinct
    sql: ${payroll_event_id} ;;
    filters: [was_cycle_accurate: "yes"]
    description: "Count of Cycles with deleted payslips or adjusted items"
    group_label: "Payroll Quality Metrics"
  }

  measure: count_cycles_w_customer_contact {
    type: count_distinct
    sql: ${payroll_event_id} ;;
    filters: [has_customer_contact: "yes"]
    description: "Count of Cycles with PCC messages about an issue"
    group_label: "Payroll Quality Metrics"
  }

  measure:  pct_cycles_ontime {
    type: number
    sql: nullif(${count_cycles_ontime}, 0) / nullif(${count_cycles}, 0) ;;
    value_format_name: percent_2
    group_label: "Payroll Quality Metrics"
  }

  measure:  pct_cycles_accurate {
    type: number
    sql: nullif(${count_cycles_accurate}, 0) / nullif(${count_cycles}, 0) ;;
    value_format_name: percent_2
    group_label: "Payroll Quality Metrics"
  }

  measure:  pct_cycles_w_customer_contact {
    type: number
    sql: nullif(${count_cycles_w_customer_contact}, 0) / nullif(${count_cycles}, 0) ;;
    value_format_name: percent_2
    group_label: "Payroll Quality Metrics"
    description: "Percentage of cycles with customer contract out of all cycles"
  }

  measure: pct_cycles_perfect {
    type: number
    sql: ${count_perfect_cycles} / nullif(${count_cycles}, 0) ;;
    value_format_name: percent_2
    group_label: "Payroll Quality Metrics"
    description: "Percentage of perfect cycles out of all cycles"
  }

  measure: pct_cycles_bad{
    type: number
    sql: ${count_bad_cycles} / nullif(${count_cycles}, 0) ;;
    value_format_name: percent_2
    group_label: "Payroll Quality Metrics"
    description: "Percentage of bad cycles out of all cycles"
  }

  measure: pct_cycles_satisfactory{
    type: number
    sql: ${count_satisfactory_cycles} / nullif(${count_cycles}, 0) ;;
    value_format_name: percent_2
    group_label: "Payroll Quality Metrics"
    description: "Percentage of satisfactory cycles out of all cycles"
  }

  measure: count_contracts_no_payslips_created {
    type: sum
    sql: ${TABLE}.contracts_no_payslips_created ;;
    group_label: "Payroll Performance Metrics"
    description: "count of contracts in payroll cycle without any payslip created"
  }

  measure: count_contracts_no_payslips_published {
    type: sum
    sql: ${TABLE}.contracts_no_payslips_published ;;
    group_label: "Payroll Performance Metrics"
    description: "count of contracts in payroll cycle without any payslip published"
  }

  measure: count_contracts_in_cycle {
    type: sum
    sql: ${TABLE}.total_contracts_in_cycle ;;
    group_label: "Payroll Performance Metrics"
    description: "count of total contracts that has any payslips created"
  }

  measure: count_rejected_payslips_by_prm {
    type: sum
    sql: ${TABLE}.count_rejected_payslips_by_prm ;;
    group_label: "Payroll Performance Metrics"
    description: "count of rejected payslips by prm"
  }

  measure: count_contracts_late_published_payslip {
    type: sum
    sql: ${TABLE}.contracts_late_published_payslip ;;
    group_label: "Payroll Performance Metrics"
    description: "count of contracts with late payslips published"
  }

  measure: count_contracts_reissued_ps_after_deadline {
    type: sum
    sql: ${TABLE}.contracts_reissued_ps_after_deadline ;;
    group_label: "Payroll Performance Metrics"
    description: "count of contracts with payslips reissued after the deadline"
  }

  measure: count_late_published_payroll_packages {
    type: sum
    sql: ${TABLE}.count_late_payroll_packages ;;
    group_label: "Payroll Performance Metrics"
    description: "count of payroll packages published after the deadline"
  }

  measure: count_total_payout_packages {
    type: sum
    sql: ${TABLE}.count_total_payout_packages ;;
    group_label: "Payroll Performance Metrics"
    description: "count of total payout packages"
  }

  measure: count_payout_packages_generated_ontime {
    type: sum
    sql: ${TABLE}.count_payout_packages_generated_ontime ;;
    group_label: "Payroll Performance Metrics"
    description: "count of ontime generated payout packages"
  }

  measure: count_rejected_payroll_cycles {
    type: count_distinct
    sql: case when ${was_rejected} then ${TABLE}.payroll_event_id else null end  ;;
    group_label: "Payroll Performance Metrics"
    description: "count rejected payroll cycles"
    drill_fields: [detail*]
  }
  measure: cycle_rejection_rate {
    type: number
    sql: ${count_rejected_payroll_cycles} / ${count_payroll_cycles} * 100  ;;
    group_label: "Payroll Performance Metrics"
    description: "% rejected payroll cycles"
    value_format: "0.00\%"
    drill_fields: [detail*]

  }


# }

}
