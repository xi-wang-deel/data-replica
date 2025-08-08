view: fact_demo_account_events {
  sql_table_name:
   -- if dev -- dev_analytics.connectivity.fact_demo_account_events
   -- if prod -- analytics.connectivity.fact_demo_account_events
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUIZ_BRITO' ;;
## Created date:03/18/25;;
## Updated date:03/18/25;;
## Description:'Stores all demo account creation attempts';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key with unique combination of fields"
    primary_key: yes
  }

  dimension: request_id {
    type: string
    sql: ${TABLE}.request_id ;;
    description: "ID for for each log event request."
  }

  dimension: log_level {
    type: string
    sql: ${TABLE}.log_level ;;
    description: "Log level (e.g., info, error)."
  }

  dimension: log_message {
    type: string
    sql: ${TABLE}.log_message ;;
    description: "Detailed log message describing the event."
  }

  dimension: demo_email {
    type: string
    sql: ${TABLE}.demo_email ;;
    description: "Email of the generated demo account."
  }

  dimension: user_email {
    type: string
    sql: ${TABLE}.user_email ;;
    description: "Email of the user creating the demo account."
  }

  dimension: client_first_name {
    type: string
    sql: ${TABLE}.client_first_name ;;
    description: "First name of the client associated with the demo account."
  }

  dimension: client_last_name {
    type: string
    sql: ${TABLE}.client_last_name ;;
    description: "Last name of the client associated with the demo account."
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "Organization name linked to the demo account."
  }

  dimension: account_type {
    type: string
    sql: ${TABLE}.account_type ;;
    description: "Indicates whether the demo account was system-generated or user-generated.

    - **System-generated**: Pre-created accounts with default settings, retrievable by users.
    - **User-generated**: Created from scratch for custom configurations."
  }

  dimension: product_combinations {
    type: string
    sql: ${TABLE}.product_combinations ;;
    description: "List of products selected for the demo account."
  }

  dimension: gp_countries {
    type: string
    sql: ${TABLE}.gp_countries ;;
    description: "List of countries where Global Payroll is enabled."
  }

  dimension: gp_pay_through_deel_countries {
    type: string
    sql: ${TABLE}.gp_pay_through_deel_countries ;;
    description: "List of countries where Global Payroll payments go through Deel."
  }

  dimension: account_creation_duration_in_minutes {
    type: number
    sql: ${TABLE}.account_creation_duration_in_minutes ;;
    description: "Time taken (in minutes) to complete the demo account creation."
  }

  dimension: is_account_generated {
    type: yesno
    sql: ${TABLE}.is_account_generated ;;
    description: "Boolean flag indicating if the demo account was successfully created."
  }

  dimension: is_error {
    type: yesno
    sql: ${TABLE}.is_error ;;
    description: "Boolean flag indicating if error occured during demo account creation."
  }

  dimension: is_analytics_enabled {
    type: yesno
    sql: ${TABLE}.is_analytics_enabled ;;
    description: "Boolean flag indicating if analytics is enabled for the demo account."
  }

  dimension: is_deel_it_enabled {
    type: yesno
    sql: ${TABLE}.is_deel_it_enabled ;;
    description: "Boolean flag indicating if Deel IT is enabled."
  }

  dimension: is_vms_enabled {
    type: yesno
    sql: ${TABLE}.is_vms_enabled ;;
    description: "Boolean flag indicating if Vendor Management System (VMS) is enabled."
  }

  dimension: is_plugins_enabled {
    type: yesno
    sql: ${TABLE}.is_plugins_enabled ;;
    description: "Boolean flag indicating if plugins is available"
  }

  dimension: is_deel_engage_enabled {
    type: yesno
    sql: ${TABLE}.is_deel_engage_enabled ;;
    description: "Boolean flag indicating if Deel Engage is available"
  }

  dimension: is_compensation_management_enabled {
    type: yesno
    sql: ${TABLE}.is_deel_engage_enabled ;;
    description: "Boolean flag indicating if compensation management is available"
  }

  dimension: is_global_payroll_enabled {
    type: yesno
    sql: ${TABLE}.is_global_payroll_enabled ;;
    description: "Boolean flag indicating if global payroll is available"
  }

  dimension: is_payroll_connect_enabled {
    type: yesno
    sql: ${TABLE}.is_payroll_connect_enabled ;;
    description: "Boolean flag indicating if payroll connect is available"
  }

  dimension: is_hris_enabled {
    type: yesno
    sql: ${TABLE}.is_hris_enabled ;;
    description: "Boolean flag indicating if HRIS is enabled"
  }

  dimension: is_peo_enabled {
    type: yesno
    sql: ${TABLE}.is_peo_enabled ;;
    description: "Boolean flag indicating if PEO is enabled"
  }

  dimension: is_mobility_enabled {
    type: yesno
    sql: ${TABLE}.is_mobility_enabled ;;
    description: "Boolean flag indicating if Mobility is enabled"
  }

  dimension: is_workflow_automation_enabled {
    type: yesno
    sql: ${TABLE}.is_workflow_automation_enabled ;;
    description: "Boolean flag indicating if Workflow Automation is enabled"
  }

  dimension: is_prevent_account_deletion_enabled {
    type: yesno
    sql: ${TABLE}.is_prevent_account_deletion_enabled ;;
    description: "Boolean flag indicating if Prevent Account Deletion is enabled"
  }

  dimension: is_global_payroll_customized {
    type: yesno
    sql: ${TABLE}.is_global_payroll_customized ;;
    description: "Boolean flag indicating if Global Payroll Customized is enabled"
  }

  dimension: is_contractor_settings_customized {
    type: yesno
    sql: ${TABLE}.is_contractor_settings_customized ;;
    description: "Boolean flag indicating if Contractor Settings is enabled"
  }

  dimension: is_eor_settings_customized {
    type: yesno
    sql: ${TABLE}.is_eor_settings_customized ;;
    description: "Boolean flag indicating if EOR settings customized is enabled"
  }

  dimension: salesforce_opportunity_id {
    type: string
    sql: ${TABLE}.salesforce_opportunity_id ;;
    description: "Salesforce Opportunity ID associated with the event, created for product showcase customer calls"
  }

  dimension: usage_type {
    type: string
    sql: ${TABLE}.usage_type ;;
    description: "Type of usage selected. Can be `general_usage`, `internal_practice` or `product_showcase_customer_call'"
  }

  dimension_group: log_saved_at {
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
    sql: ${TABLE}.log_saved_at ;;
    description: "Timestamp when the log entry was saved."
  }

  dimension_group: completed_at {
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
    sql: ${TABLE}.completed_at ;;
    description: "Timestamp when the demo account creation was successfully completed."
  }

  dimension_group: started_at {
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
    sql: ${TABLE}.started_at ;;
    description: "Timestamp when the demo account creation started."
  }

#}

}
