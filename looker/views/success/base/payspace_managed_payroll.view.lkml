view: payspace_managed_payroll {
  sql_table_name:
   -- if dev -- dev_analytics.customer_success.payspace_managed_payroll
   -- if prod -- analytics.customer_success.payspace_managed_payroll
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

  dimension: unique_key {
    group_label: "Payspace Managed Payroll Dimensions"
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key with unique combination of fields. Case title + date."
  }

  dimension: country {
    group_label: "Payspace Managed Payroll Dimensions"
    type: string
    sql: ${TABLE}.country ;;
    description: "Payspace implementation countries."
  }

  dimension: account_manager_name {
    group_label: "Payspace Managed Payroll Dimensions"
    type: string
    sql: ${TABLE}.account_manager_name ;;
    description: "Account Manager's name. At PYSP, AMs function more like our CSMs."
  }

  dimension: case_title {
    group_label: "Payspace Managed Payroll Dimensions"
    type: string
    sql: ${TABLE}.case_title ;;
    description: "Payspace case title."
  }

  dimension: implementation_type {
    group_label: "Payspace Managed Payroll Dimensions"
    type: string
    sql: ${TABLE}.implementation_type ;;
    description: "New Customer vs Migration (from SaaS to Managed Payroll)."
  }

  dimension: payspace_edition {
    group_label: "Payspace Managed Payroll Dimensions"
    type: string
    sql: ${TABLE}.payspace_edition ;;
    description: "Can be Outsourcing or Master."
  }

  dimension: opportunity_name {
    group_label: "Payspace Managed Payroll Dimensions"
    type: string
    sql: ${TABLE}.opportunity_name ;;
    description: "Name of the SFDC opportunity at PYSP."
  }

  dimension: opportunity_owner_name {
    group_label: "Payspace Managed Payroll Dimensions"
    type: string
    sql: ${TABLE}.opportunity_owner_name ;;
    description: "Name of the SFDC opportunity Owner at PYSP."
  }

  dimension: implementation_stage {
    group_label: "Payspace Managed Payroll Dimensions"
    type: string
    sql: ${TABLE}.implementation_stage ;;
    description: "PYSP implementation stage."
  }

  dimension: account_name {
    group_label: "Payspace Managed Payroll Dimensions"
    type: string
    sql: ${TABLE}.account_name ;;
    description: "PYSP account name."
  }

  dimension: business_manager_name {
    group_label: "Payspace Managed Payroll Dimensions"
    type: string
    sql: ${TABLE}.business_manager_name ;;
    description: "Account manager's manager name."
  }

  dimension_group: case_created {
    group_label: "Payspace Managed Payroll Dates"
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

  dimension_group: expected_go_live {
    group_label: "Payspace Managed Payroll Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.expected_go_live_date ;;
    description: "Expected go live date."
  }

#}

}
