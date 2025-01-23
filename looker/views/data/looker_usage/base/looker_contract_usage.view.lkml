view: looker_contract_usage {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.looker_contract_usage
   -- if prod -- analytics.data_internal.looker_contract_usage
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JUAN_DOMINGOS' ;;
## Created date:11/25/24;;
## Updated date:11/25/24;;
## Description:None;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: ""
  }

  dimension: looker_contract_id {
    type: number
    sql: ${TABLE}.looker_contract_id ;;
    description: ""
  }

  dimension: contract_start_date {
    type: date
    sql: ${TABLE}.contract_start_date ;;
    description: ""
  }

  dimension: contract_end_date {
    type: date
    sql: ${TABLE}.contract_end_date ;;
    description: ""
  }

  dimension: consumption_period {
    type: date
    sql: ${TABLE}.consumption_period ;;
    description: ""
  }

  dimension: contract_period_usage_usd {
    type: number
    sql: ${TABLE}.contract_period_usage_usd ;;
    description: ""
  }

  dimension: contract_period_usage_accumulated_usd {
    type: number
    sql: ${TABLE}.contract_period_usage_accumulated_usd ;;
    description: ""
  }

  dimension: available_commitment_usd {
    type: number
    sql: ${TABLE}.available_commitment_usd ;;
    description: ""
  }

  dimension: is_current_contract {
    type: yesno
    sql: ${TABLE}.is_current_contract ;;
    description: ""
  }

#}

}
