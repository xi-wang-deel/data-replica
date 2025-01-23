view: rpt_eor_termination_fact_jira {
  sql_table_name:
    -- if dev -- dev_analytics.rpt_success.rpt_eor_termination_fact_jira
    -- if prod -- analytics.rpt_success.rpt_eor_termination_fact_jira
    ;;

##################
#---DESCRIPTION---#
##################
## Owner: DENNIS_LUO
## Created date:10/18/23
## Updated date:10/18/23
## Data Owner: Dennis Luo, Revenue & Growth
## Slack Channel ID: D059V4XUXFW
## This model is for providing eor termination and associated jira ticket data.
## Specifically, this model is designed to provide a daily report in looker on eor termination to the customer success team.
## A row in this model represents a eor contract and the jira ticket columns per row represent the eor's organization level jira tickets


##################
#---DIMENSIONS---#
##################

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "ID of a main contract (foreign key to fact_contracts table)."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID"
  }

  dimension: employee_name {
    type: string
    sql: ${TABLE}.employee_name ;;
    description: "Name of EOR associated with contract"
  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}.employment_country ;;
    description: "Country of the employment"
  }

  dimension: company_name {
    type: string
    sql: ${TABLE}.company_name ;;
    description: "Company name"
  }

  dimension: company_country {
    type: string
    sql: ${TABLE}.company_country ;;
    description: "Country of the employment where registered"
  }

  dimension_group: actual_start_at {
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
    sql: ${TABLE}.actual_start_at ;;
    description: "Actual start date of a contract - either late start date if applicable or start date"
  }

  dimension_group: desired_end_at {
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
    sql: ${TABLE}.desired_end_at ;;
    description: "Requested termination date of contract"
  }

  dimension_group: end_at {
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
    sql: ${TABLE}.end_at ;;
    description: "End date of a contract derived from the last active SOW."
  }

  dimension: compensation_rate {
    type: number
    sql: ${TABLE}.compensation_rate ;;
    description: "Annual salary in contract's currency."
  }

  dimension: management_fee_usd {
    type: string
    sql: ${TABLE}.management_fee_usd ;;
    description: "Monthly management fee amount [USD]."
  }

  dimension: eor_management_commission {
    type: number
    sql: ${TABLE}.eor_management_commission ;;
    description: "Management commission %."
  }

  dimension: request_step__reason {
    type: string
    sql: ${TABLE}.request_step__reason ;;
    description: "Reason why termination was requested"
  }

  dimension: request_step__additional_reason {
    type: string
    sql: ${TABLE}.request_step__additional_reason ;;
    description: "Additional reason why termination was requested"
  }

  dimension: request_step__reason_detail {
    type: string
    sql: ${TABLE}.request_step__reason_detail ;;
    description: "Detailed reason / open comment why termination was requested"
  }

  dimension: benefits_operations_log {
    type: number
    sql: ${TABLE}.benefits_operations_log ;;
    description: "Number of benefits_operations_log jira tickets associated to that organization."
  }

  dimension: client_escalation {
    type: number
    sql: ${TABLE}.client_escalation ;;
    description: "Number of client_escalation jira tickets associated to that organization."
  }

  dimension: general_operations_log {
    type: number
    sql: ${TABLE}.general_operations_log ;;
    description: "Number of general_operations_log jira tickets associated to that organization."
  }

  dimension: gp_operations_log {
    type: number
    sql: ${TABLE}.gp_operations_log ;;
    description: "Number of gp_operations_log jira tickets associated to that organization."
  }

  dimension: hrx_operations_log {
    type: number
    sql: ${TABLE}.hrx_operations_log ;;
    description: "Number of hrx_operations_log jira tickets associated to that organization."
  }

  dimension: operational_excellence {
    type: number
    sql: ${TABLE}.operational_excellence ;;
    description: "Number of operational_excellence jira tickets associated to that organization."
  }

  dimension: sales_ops_feedback {
    type: number
    sql: ${TABLE}.sales_ops_feedback ;;
    description: "Number of sales_ops_feedback jira tickets associated to that organization."
  }

  dimension: scale_client_escalations {
    type: number
    sql: ${TABLE}.scale_client_escalations ;;
    description: "Number of scale_client_escalations jira tickets associated to that organization."
  }

  dimension: success_ops_feedback {
    type: number
    sql: ${TABLE}.success_ops_feedback ;;
    description: "Number of success_ops_feedback jira tickets associated to that organization."
  }

  dimension: latest_saas_change {
    type: string
    sql: ${TABLE}.latest_saas_change ;;
    description: "Percent (%) change in realized SaaS revenue during the last two completed months. This compares the sum in both months to see how large of a change the organization exhibited."
  }



}
