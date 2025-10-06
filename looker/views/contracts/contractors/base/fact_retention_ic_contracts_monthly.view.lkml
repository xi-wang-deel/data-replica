view: fact_retention_ic_contracts_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.contracts.fact_retention_ic_contracts_monthly
   -- if prod -- analytics.contracts.fact_retention_ic_contracts_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Sofia Parker' ;;
## Created date:07/16/25;;
## Updated date:07/16/25;;
## Description:'This is the view for monthly churn and retention metrics for IC and COR contracts';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    group_label: "IDs"
    sql: ${TABLE}.unique_key ;;
    description: "Unique key created by reporting month and contract id."
  }

  dimension: reporting_month {
    type: date
    group_label: "Core Info"
    sql: ${TABLE}.reporting_month ;;
    description: "Granularity of date the model reports on."
  }

  dimension: contract_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID extracted from the description of the invoice where this fee was generated"
  }

  dimension: organization_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "ID of the organization that the worker works for. FK to the organizations table."
  }

  dimension: primary_product_code {
    type: string
    group_label: "Core Info"
    sql: ${TABLE}.primary_product_code ;;
    description: "This field is under TESTING - Field to categorize data by different primary products owned by BU's within Deel. This field is utilizing the contract_type and business_unit to map to primary product codes."
  }

  dimension: business_unit {
    type: string
    group_label: "Core Info"
    sql: ${TABLE}.business_unit ;;
    description: "This field is under TESTING - Field to categorize data by different business categories within Deel"
  }

  dimension: contract_retention_status {
    type: string
    group_label: "Churn and Retention"
    sql: ${TABLE}.contract_retention_status ;;
    description: "Categorizes a contract’s retention lifecycle status for a given reporting month, based on whether the contract was retained at the start and/or end of the month and whether it’s the first month of retention."
  }

  dimension: is_retained_start_of_month {
    type: yesno
    group_label: "Churn and Retention"
    sql: ${TABLE}.is_retained_start_of_month ;;
    description: "The first retained date in the next month, for the same contract."
  }

  dimension: is_retained_end_of_month {
    type: yesno
    group_label: "Churn and Retention"
    sql: ${TABLE}.is_retained_end_of_month ;;
    description: "The last retained date in the previous month, for the same contract."
  }

  dimension: is_active_on_month {
    type: yesno
    group_label: "Churn and Retention"
    sql: ${TABLE}.is_active_on_month ;;
    description: "Boolean flag to identify if a contract is active on a given date. Note that we count a contract as active on the day of deactivation."
  }

  dimension: first_retained_date_in_month {
    type: date
    group_label: "Churn and Retention"
    sql: ${TABLE}.first_retained_date_in_month ;;
    description: "The earliest date in the month where the customer was flagged as is_retained_on_date = true."
  }

  dimension: last_retained_date_in_month {
    type: date
    group_label: "Churn and Retention"
    sql: ${TABLE}.last_retained_date_in_month ;;
    description: "The latest date in the month where the customer was flagged as is_retained_on_date = true."
  }

  dimension: number_of_all_invoices_on_month {
    type: number
    group_label: "Invoices"
    sql: ${TABLE}.number_of_all_invoices_on_month ;;
    description: "Number of total invoices issued per contract in the given month."
  }

  dimension: number_of_paid_invoices_on_month {
    type: number
    group_label: "Invoices"
    sql: ${TABLE}.number_of_paid_invoices_on_month ;;
    description: "Number of total paid invoices per contract in the given month."
  }

  dimension: new_date {
    type: date
    group_label: "Churn and Retention"
    sql: ${TABLE}.new_date ;;
    description: "The first date the contract was considered retained, only populated if this is the contract’s first retained month."
  }

  dimension: churn_date {
    type: date
    group_label: "Churn and Retention"
    sql: ${TABLE}.churn_date ;;
    description: "The last date the contract was retained in the month — used as the churn event date when applicable."
  }

  dimension: return_date {
    type: date
    group_label: "Churn and Retention"
    sql: ${TABLE}.return_date ;;
    description: "The first retained date in a month where a contract reactivates (returns)."
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_distinct_contracts {
    type: count_distinct
    group_label: "Core Info"
    label: "Count Distint Contracts"
    sql: ${contract_id} ;;
    description: "Count distinct contract Ids"
  }

#}
}
