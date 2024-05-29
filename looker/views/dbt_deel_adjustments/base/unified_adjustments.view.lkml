view: unified_adjustments {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_adjustments.unified_adjustments
   -- if prod -- analytics.dbt_deel_adjustments.unified_adjustments
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date: 05/21/24
## Updated date: 05/21/24
## Description: Table surfacing expense adjustments made on an invoice along with organization and team information

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      adjustments_id,
      contract_oid,
      contract_type,
      adjustment_status,
      adjustment_title,
      created_raw,
      adjustment_amount,
      original_currency
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate Key - adjustments_id, amount, date_of_adjustment"
  }

  dimension: adjustments_id {
    type: number
    sql: ${TABLE}.adjustments_id ;;
    description: "Sequential primary key for the table"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform"
  }

  dimension: organization_id {
    hidden: yes
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Id of an organization"
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract (payg tasks, time based, etc.)"
  }

  dimension: adjustment_status {
    type: string
    sql: ${TABLE}.adjustment_status ;;
    description: "Approval status of adjustment"
  }

  dimension: adjustment_title {
    type: string
    sql: ${TABLE}.adjustment_title ;;
    description: "Title of adjustment, provided by user"
  }

  dimension: original_currency {
    type: string
    sql: ${TABLE}.original_currency ;;
    description: "Original currency of adjustment for when it was not the contract currency"
  }

  dimension: adjustment_category_label {
    type: string
    sql: ${TABLE}.adjustment_category_label ;;
    description: "Name of the adjustment category"
  }

  dimension: category_group_label {
    type: string
    sql: ${TABLE}.category_group_label ;;
    description: "Name of the category group."
  }

  dimension: legal_company_name {
    type: string
    sql: ${TABLE}.legal_company_name ;;
    description: "The legal name of the organization"
  }

  dimension: adjustment_amount {
    type: number
    sql: ${TABLE}.adjustment_amount ;;
    description: "Adjustment amount"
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
    description: "Timestamp when the adjustment was created"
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
    description: "Timestamp when the adjustment was updated"
  }

  dimension_group: adjustment {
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
    sql: ${TABLE}.adjustment_at ;;
    description: "Timestamp provided by user for when the adjustment happened"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}
