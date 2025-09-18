view: rpt_cs_ic_risk_smb_pooled {
  sql_table_name:
    -- if dev -- dev_analytics.rpt_success.rpt_cs_ic_risk_smb_pooled
    -- if prod -- analytics.rpt_success.rpt_cs_ic_risk_smb_pooled
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: CS ;;
## Created date: 02/09/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: organization_id {
    group_label: "Organization Dimensions"
    type: string
    primary_key: yes
    sql: ${TABLE}.organization_id ;;
    description: "Unique identifier for the organization."
  }

  dimension: contract_type {
    group_label: "Contracts Dimensions"
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract: COR or IC."
  }

  dimension: organization_name {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "Name of the organization."
  }

  dimension: account_csm_segment {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.account_csm_segment ;;
    description: "CSM segment classification of the account."
  }

  dimension: account_owner {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.account_owner ;;
    description: "Salesforce account owner assigned to the organization."
  }

  dimension: account_owner_region {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.account_owner_region ;;
    description: "The region (region_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source."
  }

  dimension: csm {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.csm ;;
    description: "Customer Success Manager assigned to the organization."
  }

  dimension: poc_full_names_list {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.poc_full_names_list ;;
    description: "List of full names of the official organization POCs."
  }

  dimension: sdr_owner {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.sdr_owner ;;
  }

  dimension: total_arr_saas {
    group_label: "Organization Dimensions"
    description: "Annual recurring revenue where the revenue stream has is_saas as true"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_arr_saas ;;
  }

  dimension: count_total_contracts_active {
    group_label: "Contracts Dimensions"
    type: number
    sql: ${TABLE}.count_total_contracts_active ;;
  }

  dimension: poc_email {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.poc_email ;;
    description: "Primary point of contact email for the organization."
  }

  dimension: max_active_contracts {
    group_label: "Contracts Dimensions"
    type: number
    sql: ${TABLE}.max_active_contracts_ty ;;
    description: "Maximum number of active IC contracts observed year-to-date for the organization."
  }

  dimension: date_max_active_contracts {
    group_label: "Contracts Dimensions"
    type: date
    sql: ${TABLE}.date_max_active_contracts_ty ;;
    description: "Date on which the maximum active contracts were observed year-to-date."
  }

  dimension: deactivated_contract_oids {
    group_label: "Contracts Dimensions"
    type: string
    sql: ${TABLE}.deactivated_contract_oids ;;
    description: "List of contract oids that were deactivated for the organization."
  }

  dimension: deactivated_contract_ids {
    group_label: "Contracts Dimensions"
    type: string
    sql: ${TABLE}.deactivated_contract_ids ;;
    description: "List of contract IDs that were deactivated for the organization."
  }

  dimension: termination_ids {
    group_label: "Terminations"
    type: string
    sql: ${TABLE}.termination_ids ;;
    description: "List of termination IDs for the organization."
  }

  dimension: termination_created_at_dates {
    group_label: "Terminations"
    type: string
    sql: ${TABLE}.termination_created_at_dates ;;
    description: "Array that aggregates all the termination created at dates."
  }

  dimension: deactivated_contracts_this_week {
    group_label: "Contracts Dimensions"
    type: number
    sql: ${TABLE}.deactivated_contracts_this_week ;;
    description: "Number of contracts that were deactivated within the last 7 days."
  }

  dimension: expected_end_dates {
    group_label: "Dates"
    type: string
    sql: ${TABLE}.expected_end_dates ;;
    description: "Array that aggregates all the expected end dates."
  }

  dimension: reporting_date {
    group_label: "Dates"
    type: date
    sql: ${TABLE}.reporting_date ;;
    description: "Date of the report"
  }

  dimension: deactivation_window_start {
    group_label: "Dates"
    type: date
    sql: ${TABLE}.deactivation_window_start ;;
    description: "Since the report looks at last 7 days, this marks the date of the start of the window."
  }

  dimension: deactivation_window_end {
    group_label: "Dates"
    type: date
    sql: ${TABLE}.deactivation_window_end ;;
    description: "Since the report looks at last 7 days, this marks the date of the end of the window."
  }

#}

}
