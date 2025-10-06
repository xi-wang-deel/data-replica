view: rpt_eor_payroll_cycle_quality {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.rpt_payroll.rpt_eor_payroll_cycle_quality
   -- if prod -- analytics.rpt_payroll.rpt_eor_payroll_cycle_quality
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:06/10/2024;;
## Updated date:06/12/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      payroll_cycle_reference,
      legal_entity_name,
      cycle_start_date,
      cycle_end_date,
      cycle_quality,
      count_payslips,
      has_qa_flags,
      has_single_g2n_upload,
      has_corrected_payroll_packages,
      was_payslip_ontime,
      was_payment_ontime,
      was_payslips_reuploaded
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
    description: "Identify the payroll event (cycle)"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "The name of the legal entity"
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Identify the entity running the payroll event"
  }

  dimension: payroll_cycle_reference {
    type: string
    sql: ${TABLE}.payroll_cycle_reference ;;
    description: "Cycle reference"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "Code of the country to which the entity belongs"
  }

  dimension_group: cycle_start {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cycle_start_date ;;
    description: "Cycle start date"
  }

  dimension_group: cycle_end {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.cycle_end_date ;;
    description: "Cycle end date"
  }

  dimension: net_salaries {
    type: number
    sql: ${TABLE}.net_salaries ;;
    description: "g2n net salary value"
  }

  dimension: expected_pay_date {
    type: date
    sql: ${TABLE}.expected_pay_date ;;
    description: "Expected pay date from payroll calendar"
  }

  dimension: first_payroll_submitted {
    type: date
    sql: ${TABLE}.first_payroll_submitted_at ;;
    description: "First date the client submitted the payroll report"
  }

  dimension: payslips_publish_ontime_rate {
    type: number
    sql: ${TABLE}.payslips_publish_ontime_rate ;;
    description: "The percentage of all payslips published ontime out of all payslips published"
  }

  dimension: payslips_publish_rate {
    type: number
    sql: ${TABLE}.payslips_publish_rate ;;
    description: "The percentage of payslips published out of all payslips created"
  }

  dimension: payment_ontime_rate {
    type: number
    sql: ${TABLE}.payment_ontime_rate ;;
    description: "The percentage of payment being completed on time"
  }

  dimension: error_pcc_messages_per_cycle {
    type: number
    sql: ${TABLE}.error_pcc_messages_per_cycle ;;
    description: "The number of payroll communication center messages per cycle"
  }

  dimension: entity_tenure_days {
    type: number
    sql: ${TABLE}.entity_tenure_days ;;
    description: "The number of days the entity has been existed"
  }

  dimension: cycle_order {
    type: number
    sql: ${TABLE}.cycle_order ;;
    description: "The order of the cycle for that entity, e.g, 1 = first cycle of the entity"
  }

  dimension: was_payslip_ontime {
    type: yesno
    sql: ${TABLE}.was_payslip_ontime ;;
    description: "Boolean indicates whether all payslips was published on time"
  }

  dimension: was_payslips_reuploaded {
    type: yesno
    sql: ${TABLE}.was_payslips_reuploaded ;;
    description: "Boolean indicates whether there were payslips being reuploaded"
  }

  dimension: has_single_g2n_upload {
    type: yesno
    sql: ${TABLE}.has_single_g2n_upload ;;
    description: "Boolean indicates whether the cycle has a singl2 g2n upload"
  }

  dimension: has_qa_flags {
    type: yesno
    sql: ${TABLE}.has_qa_flags ;;
    description: "Boolean indicates whether the cycle has qa flags"
  }

  dimension: has_corrected_payroll_packages {
    type: yesno
    sql: ${TABLE}.has_corrected_payroll_packages ;;
    description: "Boolean indicates whether the cycle has corrected payroll pakcages"
  }

  dimension: was_payment_ontime {
    type: yesno
    sql: ${TABLE}.was_payment_ontime ;;
    description: "Boolean indicates whether all payment requests was completed on time"
  }

  dimension: cycle_quality {
    type: string
    sql: ${TABLE}.cycle_quality ;;
    description: "The cycle quality, e.g, good, perfect, bad or missing calendar"
  }

  dimension: was_g2n_uploaded_ontime {
    type: yesno
    sql: ${TABLE}.was_g2n_uploaded_ontime ;;
    description: "Boolean indicates whether the last g2n version was uploaded before due date"
  }

  dimension: last_g2n_uploaded_at {
    type: date_time
    sql: ${TABLE}.last_g2n_uploaded_at ;;
    description: "Timestamp of the last g2n uploaded"

  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_payroll_cycles_with_drillfields {
    type: count_distinct
    sql: ${payroll_event_id} ;;
    drill_fields: [
      payroll_event_id,
      legal_entity_name,
      cycle_start_date,
      cycle_end_date,
      cycle_quality,
      rpt_payroll_quality_by_contract.contract_oid,
      rpt_payroll_quality_by_contract.contract_payroll_quality,
      rpt_payroll_quality_by_contract.has_payslip_published_ontime,
      rpt_payroll_quality_by_contract.payslip_publishing_status,
      rpt_payroll_quality_by_contract.has_g2n_generated_after_payroll_published,
      rpt_payroll_quality_by_contract.was_cycle_accurate,
      rpt_payroll_quality_by_contract.was_rejected,
      rpt_payroll_quality_by_contract.was_payment_ontime,
      rpt_payroll_quality_by_contract.payment_request_status,
      rpt_payroll_quality_by_contract.has_customer_contact
      ]
    description: "Count number of payroll cycles with contract level drill fields"
  }

  measure: count_payroll_cycles {
    type: count_distinct
    sql: ${payroll_event_id} ;;
    drill_fields: [detail*]
    description: "Count number of payroll cycles with payroll cycle drill fields"
  }


  measure: count_g2n_version {
    type: sum
    sql: ${TABLE}.count_g2n_completed_version ;;
    description: "Count how many versions of G2N were uploaded successfully"
  }

  measure: avg_g2n_count {
    type: average
    value_format: "0.00"
    sql: ${TABLE}.count_g2n_completed_version ;;
    group_label: "Payroll Quality Metrics"
    description: "avg g2n reports generated"
  }


  measure: count_payslips {
    type: sum
    sql: ${TABLE}.count_payslips ;;
    description: "Count the numbers of payslip"
  }

  measure: count_payslips_deleted {
    type: sum
    sql: ${TABLE}.count_payslips_deleted ;;
    description: "Count the numbers of deleted payslip"
  }

  measure: count_payslips_published {
    type: sum
    sql: ${TABLE}.count_payslips_published ;;
    description: "Count payslips published"
  }

  measure: count_payslips_published_on_time {
    type: sum
    sql: ${TABLE}.count_payslips_published_on_time ;;
    description: "Count payslips published on time"
  }

  measure: count_qa_flag {
    type: sum
    sql: ${TABLE}.count_qa_flag ;;
    description: "Count the numbers of qa flag for that payroll cycle"
  }

  measure: g2n_total_employees {
    type: sum
    sql: ${TABLE}.g2n_total_employees ;;
    description: "number of contracts in g2n report"
  }

  measure: count_payslips_deleted_after_publishing {
    type: sum
    sql: ${TABLE}.count_payslips_deleted_after_publishing ;;
    description: "Count the numbers of deleted payslip after publishing"
  }

  measure: count_payment_completed_ontime {
    type: sum
    sql: ${TABLE}.count_payment_completed_ontime ;;
    description: "Count how many payment requests were completed before expected pay date"
  }

  measure: count_payment_created_ontime {
    type: sum
    sql: ${TABLE}.count_payment_created_ontime ;;
    description: "Count how many payment requests were created before expected pay date"
  }

  measure: count_contracts_payroll_package {
    type: sum
    sql: ${TABLE}.count_contracts_payroll_package ;;
    description: "Count number of contracts in that cycle from payroll packages data"
  }

  measure: total_payroll_packages {
    type: sum
    sql: ${TABLE}.total_payroll_packages ;;
    description: "The number of payroll packages"
  }

  measure: count_corrected_payroll_packages {
    type: sum
    sql: ${TABLE}.count_corrected_payroll_packages ;;
    description: "Count the numbers of corrected payroll packages"
  }

  measure: count_payslip_packages {
    type: sum
    sql: ${TABLE}.count_payslip_packages ;;
    description: "Count the numbers of payslip packages"
  }

  measure: count_corrected_payslip_packages {
    type: sum
    sql: ${TABLE}.count_corrected_payslip_packages ;;
    description: "Count the numbers of corrected payslip packages"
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

  measure: count_contracts_with_payslips {
    type: sum
    sql: ${TABLE}.count_contracts_with_payslips ;;
    group_label: "Payroll Performance Metrics"
    description: "count of contracts with payslip generated"
  }

  measure: count_contracts_no_published_payslip {
    type: sum
    sql: ${TABLE}.count_contracts_no_published_payslip ;;
    group_label: "Payroll Performance Metrics"
    description: "count of contracts with payslip generated but not published"
  }

  measure: count_contracts_late_payslips {
    type: sum
    sql: ${TABLE}.count_contracts_late_payslips ;;
    group_label: "Payroll Performance Metrics"
    description: "count of contracts with payslip published late"
  }

#}

}
