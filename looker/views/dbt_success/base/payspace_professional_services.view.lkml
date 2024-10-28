view: payspace_professional_services {
  sql_table_name:
   -- if dev -- dev_analytics.customer_success.payspace_professional_services
   -- if prod -- analytics.customer_success.payspace_professional_services
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MONIKA_PAVLOVA' ;;
## Created date:10/25/24;;
## Updated date:10/25/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: case_number {
    group_label: "Payspace Professional Services Dimensions"
    primary_key: yes
    type: string
    sql: ${TABLE}.case_number ;;
    description: "Payspace case number - unique identifier."
  }

  dimension: country {
    group_label: "Payspace Professional Services Dimensions"
    type: string
    sql: ${TABLE}.country ;;
    description: "Payspace implementation countries."
  }

  dimension: case_title {
    group_label: "Payspace Professional Services Dimensions"
    type: string
    sql: ${TABLE}.case_title ;;
    description: "Payspace case title."
  }

  dimension: opportunity_owner_name {
    group_label: "Payspace Professional Services Dimensions"
    type: string
    sql: ${TABLE}.opportunity_owner_name ;;
    description: "Name of the SFDC opportunity Owner at PYSP."
  }

  dimension: payspace_edition {
    group_label: "Payspace Professional Services Dimensions"
    type: string
    sql: ${TABLE}.payspace_edition ;;
    description: "Light, Premium and Master. These are different editions of PYSP (similar to Deel Gainsight Success Plans Types)."
  }

  dimension: implementation_modules {
    group_label: "Payspace Professional Services Dimensions"
    type: string
    sql: ${TABLE}.implementation_modules ;;
    description: "Modules are integrations. Tech stack."
  }

  dimension: opportunity_name {
    group_label: "Payspace Professional Services Dimensions"
    type: string
    sql: ${TABLE}.opportunity_name ;;
    description: "Name of the SFDC opportunity at PYSP."
  }

  dimension: account_name {
    group_label: "Payspace Professional Services Dimensions"
    type: string
    sql: ${TABLE}.account_name ;;
    description: "PYSP account name."
  }

  dimension: case_owner {
    group_label: "Payspace Professional Services Dimensions"
    type: string
    sql: ${TABLE}.case_owner ;;
    description: "PYSP case owner."
  }

  dimension: is_case_closed {
    group_label: "Payspace Professional Services Booleans"
    type: yesno
    sql: ${TABLE}.is_case_closed ;;
    description: "Boolean true/false if the case is closed."
  }

  dimension_group: case_created {
    group_label: "Payspace Professional Services Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.case_created_date ;;
    description: "Case created date."
  }

  dimension_group: start {
    group_label: "Payspace Professional Services Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.start_date ;;
    description: "Start date of the implementation."
  }

  dimension_group: close {
    group_label: "Payspace Professional Services Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.close_date ;;
    description: "Close date of the implementation."
  }

#}

}
