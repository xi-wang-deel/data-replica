view: treasury_funding_tasks {
  sql_table_name:
   -- if dev -- dev_analytics.treasury.treasury_funding_tasks
   -- if prod -- analytics.treasury.treasury_funding_tasks
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:05/30/25;;
## Updated date:05/30/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: funding_tasks_id {
    type: string
    sql: ${TABLE}.funding_tasks_id ;;
    group_label: "  IDs"
    description: "pk"
  }

  dimension: financial_account_id {
    type: string
    sql: ${TABLE}.financial_account_id ;;
    group_label: "  IDs"
    description: "Reference to financial account"
  }

  dimension: transfer_id {
    type: string
    sql: ${TABLE}.transfer_id ;;
    group_label: "  IDs"
    description: "Reference to the transfer generated from the funding task."
  }

  dimension: deel_legal_entity_id {
    type: string
    sql: ${TABLE}.deel_legal_entity_id ;;
    group_label: "  IDs"
    description: "Deel legal entity id"
  }

  dimension: payout_package_id {
    type: string
    sql: ${TABLE}.payout_package_id ;;
    group_label: "  IDs"
    description: "Payout package id"
  }

  dimension: financial_account_name {
    type: string
    sql: ${TABLE}.financial_account_name ;;
    description: "Account internal name"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Legal entity name"
  }

  dimension: payment_type {
    type: string
    sql: ${TABLE}.payment_type ;;
    description: "Payment type"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "FK to country code for the funding task"
  }

  dimension: funding_status {
    type: string
    sql: ${TABLE}.funding_status ;;
    description: "The status of the funding (INSUFFICIENT, FUNDED, EXECUTING)"
  }

  dimension: funding_type {
    type: string
    sql: ${TABLE}.funding_type ;;
    description: "The type of the funding (INTERNAL, EXTERNAL)"
  }

  dimension: payout_type {
    type: string
    sql: ${TABLE}.payout_type ;;
    description: "The payout type of the funding (EOR_OFFCYCLE, GP_LIABILITIES, EOR_SALARY, GP_SALARY, EOR_LIABILITIES)"
  }

  dimension: product {
    type: string
    sql: ${TABLE}.product ;;
    description: "The product of the account (EOR, GP)"
  }

  dimension: amount_total {
    type: number
    sql: ${TABLE}.amount_total ;;
    value_format_name: decimal_2
    group_label: "  Amounts"
    description: "Total amount that should be paid from this account for this funding task."
  }

  dimension: amount_paid {
    type: number
    sql: ${TABLE}.amount_paid ;;
    value_format_name: decimal_2
    group_label: "  Amounts"
    description: "Total amount that was paid for this funding task."
  }

  dimension: external_funded_amount {
    type: number
    sql: ${TABLE}.external_funded_amount ;;
    value_format_name: decimal_2
    group_label: "  Amounts"
    description: "Total amount that was funded externaly."
  }

  dimension: funded_amount {
    type: number
    sql: ${TABLE}.funded_amount ;;
    value_format_name: decimal_2
    group_label: "  Amounts"
    description: "The amount funded for this account on this month through the platform."
  }

  dimension: funding_amount {
    type: number
    sql: ${TABLE}.funding_amount ;;
    value_format_name: decimal_2
    group_label: "  Amounts"
    description: "Funding amount"
  }

  dimension: buffer_percent {
    type: number
    sql: ${TABLE}.buffer_percent ;;
    value_format_name: decimal_4
    group_label: "  Amounts"
    description: "Buffer percent used for forecast calculation. Min 0, Max 100."
  }

  dimension: previous_month_salaries_total {
    type: number
    sql: ${TABLE}.previous_month_salaries_total ;;
    value_format_name: decimal_2
    group_label: "  Amounts"
    description: "Previous month salaries total paid from this account."
  }

  dimension: previous_month_liabilities_total {
    type: number
    sql: ${TABLE}.previous_month_liabilities_total ;;
    value_format_name: decimal_2
    group_label: "  Amounts"
    description: "Previous month liabilities total paid from this account."
  }

  dimension: mark_as_funded {
    type: yesno
    sql: ${TABLE}.mark_as_funded ;;
    description: "Flag to be used to mark account as funded although forecast amount > funded amount."
  }

  dimension_group: cycle {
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
    sql: ${TABLE}.cycle ;;
    description: "The month for forecasting"
  }

  dimension_group: due {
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
    sql: ${TABLE}.due_at ;;
    description: "The due date when task must be funded."
  }

  dimension_group: payout_executing {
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
    sql: ${TABLE}.payout_executing_at ;;
    description: "Payout execution time"
  }

  dimension_group: external_funded {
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
    sql: ${TABLE}.external_funded_at ;;
    description: "Funded at"
  }

  dimension_group: created {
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
    sql: ${TABLE}.created_at ;;
    description: "Created at"
  }

  dimension_group: updated {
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
    sql: ${TABLE}.updated_at ;;
    description: "Updated at"
  }

#}

}
