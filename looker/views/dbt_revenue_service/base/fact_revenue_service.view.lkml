view: fact_revenue_service {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_revenue_service.fact_revenue_service
   -- if prod -- analytics.dbt_revenue_service.fact_revenue_service
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Kevyn Borges, Thomas Chan, GTM Analytics Team
## Created date: 2024-04-23
## Updated date: 2024-04-23
## Description: Revenue service table. This table is WIP -- use the Revenue explore for official revenue figures.
##              Currently used to visualize deltas between tables.

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      revenue_entry_id,
      finance_recognition_date,
      sales_recognition_date,
      revenue_stream_id,
      revenue_in_usd
    ]
  }

  set: metadata {
    fields: [
      organization_id,
      contract_id,
      invoice_id,
      team_id,
      profile_id,
      transaction_id
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension_group: finance_recognition {
    type: time
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.finance_recognition_date ;;
  }

  dimension_group: sales_recognition {
    type: time
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.sales_recognition_date ;;
  }

  dimension_group: created {
    type: time
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
  }

  dimension: revenue_entry_id {
    primary_key: yes
    type: number
    sql: ${TABLE}.revenue_entry_id ;;
    description: "Primary key: unique for each revenue entry"
  }

  dimension: revenue_stream_id {
    type: number
    sql: ${TABLE}.revenue_stream_id ;;
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
  }

  dimension: revenue_key {
    type: string
    sql: ${TABLE}.revenue_key ;;
    description: "Idempotency key"
  }


  dimension: contract_id {
    type: string
    sql: ${TABLE}.contract_id ;;
  }

  dimension: invoice_id {
    type: string
    sql: ${TABLE}.invoice_id ;;
  }

  dimension: team_id {
    type: string
    sql: ${TABLE}.team_id ;;
  }

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
  }

  dimension: transaction_id {
    type: string
    sql: ${TABLE}.transaction_id ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
  }

  dimension: recognition_type {
    type: string
    sql: ${TABLE}.recognition_type ;;
    description: "Is either FINANCE or SALES"
  }

  dimension: revenue_in_local_currency {
    hidden: yes
    type: number
    sql: ${TABLE}.revenue_in_local_currency ;;
  }

  dimension: revenue_in_usd {
    hidden: yes
    type: number
    sql: ${TABLE}.revenue_in_usd ;;
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    type: count
    value_format_name: decimal_0
    description: "Count the number of revenue entries"
    drill_fields: [detail*, metadata*]
  }

  measure: sum_revenue_in_local_currency {
    type: sum
    label: "Sum Revenue in Local Currency"
    sql:${revenue_in_local_currency} ;;
    value_format_name: decimal_0
    drill_fields: [detail*, metadata*]
  }

  measure: sum_revenue_in_usd {
    type: sum
    label: "Sum Revenue in USD"
    sql: ${revenue_in_usd} ;;
    value_format_name: usd_0
    drill_fields: [detail*, metadata*]
  }

#}

}
