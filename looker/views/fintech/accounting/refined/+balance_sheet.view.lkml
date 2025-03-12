include: "../base/balance_sheet.view.lkml"
view: +balance_sheet {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrque Akio
## Created date:11/03/25;;
## Updated date:11/03/25;;


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{
    set: detail {
      fields: []
    }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: balance_date_filter {
    type: string
    label: "Balance Date Filter"
    sql: TO_CHAR(${balance_raw}, 'YYYY-MM') ;;
    description: "string showing the balance month, use for filters"
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: sum_je_standard_balance_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${je_standard_balance_usd} ;;
    description: "Cumulative USD balance from standard journal entries up to the balance date"
  }

  measure: sum_je_reversal_balance_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${je_reversal_balance_usd} ;;
    description: "Cumulative USD balance from reversal journal entries up to the balance date"
  }

  measure: sum_fx_reevaluation_standard_balance_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${fx_reevaluation_standard_balance_usd} ;;
    description: "Cumulative USD balance from standard FX revaluation entries (excluding reversals) up to the balance date"
  }

  measure: sum_fx_reevaluation_reversal_balance_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${fx_reevaluation_reversal_balance_usd} ;;
    description: "USD amount reversed due to FX revaluation, accumulated up to the balance date"
  }

  measure: sum_account_balance_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${account_balance_usd} ;;
    description: "Cumulative USD account balance as of the balance date, incorporating all journal entries (JE) and FX revaluations"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
