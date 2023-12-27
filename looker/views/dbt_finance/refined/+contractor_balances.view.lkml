include: "/looker/views/dbt_finance/base/contractor_balances.view.lkml"
view: +contractor_balances {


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
      transaction_id,
      transaction_type,
      transaction_currency,
      amount_local_currency,
      amount_usd,
      cumulative_sum_amount_local_currency,
      cumulative_sum_amount_usd,
      negative_local_currency_balance_occurrence_counter,
      is_current_balance,
      is_contractor_blocked,
      created_time
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_distinct_profiles {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [details*]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
