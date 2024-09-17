include: "/looker/views/dbt_finance/base/contractor_balances_daily.view.lkml"
view: +contractor_balances_daily {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2023-11-28
## Updated date: 2023-12-26


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{
  set: details {
    fields: [
      profile_id,
      balance_eod_usd,
      is_deel_internal,
      is_last_day_month,
      balance_date
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: day_balance_at {
    type: number
    group_label: "Custom Dimensions"
    description: "EXTRACT(day FROM ${balance_raw})"
    sql: EXTRACT(day FROM ${balance_raw});;
  }

  dimension: is_balance_negative {
    type: yesno
    group_label: "Custom Dimensions"
    description: " ${balance_eod_usd} < 0"
    sql: ${balance_eod_usd} < 0;;
  }

  dimension: is_balance_positive {
    type: yesno
    group_label: "Custom Dimensions"
    description: " ${balance_eod_usd} > 0"
    sql: ${balance_eod_usd} > 0;;
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_distinct_profiles {
    type: count_distinct
    description: "Count distinct profile_id"
    sql: ${profile_id} ;;
    drill_fields: [details*]
  }
  measure: total_balance_usd {
    type: sum
    description: "sum balance_eod_usd"
    sql: ${balance_eod_usd} ;;
    drill_fields: [details*]
    value_format_name: currency_value_format
  }
  measure: total_balance_lc {
    type: sum
    description: "sum balance_eod_lc"
    sql: ${balance_eod_lc} ;;
    drill_fields: [details*]
    value_format_name: currency_value_format
  }
  measure: total_liability_usd {
    type: sum
    description: "sum(iff(${balance_eod_usd}>0, ${balance_eod_usd}, 0))"
    sql: iff(${balance_eod_usd}>0, ${balance_eod_usd}, 0)  ;;
    drill_fields: [details*]
    value_format_name: currency_value_format
  }
  measure: data_freshness {
    type: min
    group_label: "Metadata"
    description: "Data freshness calculated based on the most recent Fivetran sync time, in hours"
    value_format_name: decimal_1
    sql: datediff(minute, ${TABLE}._fivetran_synced, CURRENT_TIMESTAMP()) / 60 ;;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
