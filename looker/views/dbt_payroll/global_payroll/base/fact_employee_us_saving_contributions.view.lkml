access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}

view: fact_employee_us_saving_contributions {
  label: "fact_employee_us_saving_contributions"
  sql_table_name:
   -- if dev -- dev_analytics.dbt_payroll.fact_employee_us_saving_contributions
   -- if prod -- analytics.dbt_payroll.fact_employee_us_saving_contributions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:05/15/2024;;
## Updated date:05/15/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: legal_entity_id {
    type: string
    sql: ${TABLE}.legal_entity_id ;;
    description: "Legal entity id"
  }

  dimension: employee_id {
    type: string
    sql: ${TABLE}.employee_id ;;
    description: "Employee id"
  }

  dimension: employee_name {
    required_access_grants: [can_access_pii_data]
    type: string
    sql: ${TABLE}.employee_name ;;
    description: "Employee name"
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Payroll event id"
  }

  dimension: employment_id {
    type: string
    sql: ${TABLE}.employment_id ;;
    description: "Employment id"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Contract Oid"
  }

  dimension: employment_payroll_event_id {
    type: number
    sql: ${TABLE}.employment_payroll_event_id ;;
    description: "Employment payroll event id"
  }

  dimension: item_type {
    type: string
    sql: ${TABLE}.item_type ;;
    description: "Item template type"
  }

  dimension: label {
    type: string
    sql: ${TABLE}.label ;;
    description: "Item label"
  }

  dimension: input_payroll_report_column_id {
    type: string
    sql: ${TABLE}.input_payroll_report_column_id ;;
    description: "Input payroll report column id"
  }

  dimension: input_unit_of_measure {
    type: string
    sql: ${TABLE}.input_unit_of_measure ;;
    description: "Input unit of measure"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_employees {
    hidden: no
    type: count_distinct
    sql: ${contract_oid} ;;
    drill_fields: [contract_oid,employee_name, item_type, label, input_unit_of_measure, input_value, output_value]
  }

  measure: input_value {
    type: sum
    sql: ${TABLE}.input_value ;;
    description: "Input value"
    value_format: "0.00"
  }

  measure: output_value {
    type: sum
    sql: ${TABLE}.output_value ;;
    description: "Output value"
    value_format: "$#.00;($#.00)"
    drill_fields: [contract_oid,employee_name, item_type, label, input_unit_of_measure, input_value, output_value]

  }

#}

}
