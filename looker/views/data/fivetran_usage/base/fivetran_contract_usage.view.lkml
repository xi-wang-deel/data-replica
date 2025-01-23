view: fivetran_contract_usage {
  sql_table_name:
   -- if dev -- dev_analytics.data_internal.fivetran_contract_usage
   -- if prod -- analytics.data_internal.fivetran_contract_usage
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JUAN_DOMINGOS' ;;
## Created date:11/22/24;;
## Updated date:11/22/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      contract_id,
      consumption_period_date,
      contract_start_date,
      contract_end_date,
      destination_name,
      contract_period_usage_usd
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
    description: "Table hash unique key composed by the following fields: contract_id and consumption_period.
    "
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "A sequential number, manually generated to uniquely identify a Fivetran contract record."
  }

  dimension: contract_start_date {
    type: date
    sql: ${TABLE}.contract_start_date ;;
    description: "The first day of validity of a Fivetran contract."
  }

  dimension: contract_end_date {
    type: date
    sql: ${TABLE}.contract_end_date ;;
    description: "The last day of validity of a Fivetran contract."
  }

  dimension: destination_name {
    type: string
    sql: ${TABLE}.destination_name ;;
    description: "The Fivetran Destination to which the usage is associated to.
    "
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
    description: "A data value that refers to the contract usage period, this field is always placed
    on the first day of the reference month, once it's built based on a date_trunc function."
  }

  dimension: contract_period_usage_usd {
    type: number
    sql: ${TABLE}.contract_period_usage_usd ;;
    description: "The Fivetran contract usage in USD for the given period."
  }

  dimension: contract_period_usage_accumulated_usd {
    type: number
    sql: ${TABLE}.contract_period_usage_accumulated_usd ;;
    description: "The accumulated Fivetran contract usage in USD until the given period."
  }

  dimension: available_commitment_usd {
    type: number
    sql: ${TABLE}.available_commitment_usd ;;
    description: "The available Fivetran commitment/budget at the given period."
  }

  dimension: is_currently_active {
    type: yesno
    sql: ${TABLE}.is_currently_active ;;
    description: "A boolean flag that indicates if the records refers to the current fivetran contract, this field is defined
    by checking if the current date is between contract start date and contract end date."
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

}
