view: snowflake_contract_usage {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.snowflake_contract_usage
   -- if prod -- analytics.data_internal.snowflake_contract_usage
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JUAN_DOMINGOS' ;;
## Created date:11/21/24;;
## Updated date:11/21/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      consumption_period_date,
      contract_period_usage_usd,
      contract_period_usage_accumulated_usd,
      available_commitment_usd
    ]
  }

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Table hash unique key composed by the following fields: contract_number and consumption_period.
    "
  }

  dimension: contract_number {
    type: number
    sql: ${TABLE}.contract_number ;;
    description: "Snowflake formal contract number."
  }

  dimension_group: contract_start_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contract_start_date ;;
    description: "Snowflake contract start date."
  }

  dimension_group: contract_end_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contract_end_date ;;
    description: "Snowflake contract end date."
  }

  dimension_group: consumption_period {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.consumption_period ;;
    description: "Snowflake usage period, formatted as day."
  }

  dimension: contract_period_usage_usd {
    type: number
    sql: ${TABLE}.contract_period_usage_usd ;;
    description: "Snowflake contract period consumption in USD."
  }

  dimension: contract_period_usage_accumulated_usd {
    type: number
    sql: ${TABLE}.contract_period_usage_accumulated_usd ;;
    description: "Snowflake accumulated contract usage in USD until the current period."
  }

  dimension: available_commitment_usd {
    type: number
    sql: ${TABLE}.available_commitment_usd ;;
    description: "Snowflake contract available commitment in USD."
  }

  dimension: is_current_contract {
    type: yesno
    sql: ${TABLE}.is_current_contract ;;
    description: "A boolean flag that indicates if it's the current Snowflake contract."
  }

#}

##################
#---MEASURES---#
##################

#{

  measure: min_available_commitment {
    group_label: "Min Available Commitment"
    hidden: no
    type: min
    sql: ${TABLE}.available_commitment_usd ;;
    value_format_name: usd
  }

  measure: sum_contract_period_usage_usd {
    group_label: "Sum Total Price"
    hidden: no
    type: sum
    value_format_name: usd
    sql: ${TABLE}.contract_period_usage_usd ;;
    description: "Sum total spent value in a given period."
    drill_fields: [detail*]
  }

#}

}
