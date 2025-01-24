access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}


view: fact_employee_payroll_taxes {
  label: "fact_employee_payroll_taxes"
  sql_table_name:
    -- if dev -- dev_analytics.payroll.fact_employee_payroll_taxes
    -- if prod -- analytics.payroll.fact_employee_payroll_taxes
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:02/28/2024;;
## Updated date:02/29/24;;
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
      contract_oid,
      employee_name,
      tax_name,
      tax_code,
      tax_type,
      tax_amount,
      tax_created_at_time,
      tax_updated_at_time
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key/primary key of the table"
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "payroll event id of the cycle that tax was paid in"
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Legal entity id of the employee"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Contract oid of the employee who associate with the tax"
  }

  dimension: employee_name {
    required_access_grants: [can_access_pii_data]
    type: string
    sql: ${TABLE}.employee_name ;;
    description: "Name of the employee associated with the tax"
  }

  dimension: employee_id {
    type: string
    sql: ${TABLE}.employee_id ;;
    description: "Employee ID of the employee who associate with the tax"
  }

  dimension: tax_name {
    type: string
    sql: ${TABLE}.tax_name ;;
    description: "Name of the tax"
  }

  dimension: tax_code {
    type: string
    sql: ${TABLE}.tax_code ;;
    description: "Code name of the tax"
  }

  dimension: tax_type {
    type: string
    sql: ${TABLE}.tax_type ;;
    description: "Type of the tax (e.g, EE vs ER)"
  }

  dimension: tax_amount {
    type: string
    sql: ${TABLE}.tax_amount ;;
    description: "Tax amount of the adjustment item"
  }

  dimension: gross_wages {
    type: number
    sql: ${TABLE}.gross_wages ;;
    description: "The gross wage of the employee"
  }

  dimension: subject_wages_without_limit {
    type: number
    sql: ${TABLE}.subject_wages_without_limit ;;
    description: ""
  }

  dimension: taxable_wages {
    type: number
    sql: ${TABLE}.taxable_wages ;;
    description: ""
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal entity name"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Organization id"
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "Organization name"
  }

  dimension_group: tax_created_at {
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
    sql: ${TABLE}.tax_created_at ;;
    description: "Tax created at timestamp"
  }

  dimension_group: tax_updated_at {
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
    sql: ${TABLE}.tax_updated_at ;;
    description: "Tax updated at timestamp"
  }

  dimension: adjusted_payroll_id {
    type: string
    sql: ${TABLE}.adjusted_payroll_id ;;
    description: "Payroll event id of the original payroll cycle that the adjustment was made for, null if the tax paid wasn't an adjustment"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_entities {
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    drill_fields: [detail*]
  }

  measure: total_tax_amount {
    type: sum
    sql: ${tax_amount} ;;
    value_format: "$#,##0.00"
    drill_fields: [detail*]
  }

  measure: total_tax_amount_by_client {
    type: sum
    sql: ${tax_amount} ;;
    value_format: "$#,##0.00"
    drill_fields: [organization_id, organization_name, total_tax_amount_by_client]
  }



#}

}
