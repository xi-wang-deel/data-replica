include: "../base/netsuite_transaction_lines.view.lkml"
view: +netsuite_transaction_lines {


##################
#---VIEW ADMIN---#
##################

## Owner: Janmot Antonin
## Created date:03/01/25;;
## Updated date:03/01/25;;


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
      fields: [unique_key, transaction_id,
                transaction_date, reversal_date,
                account_number, account_name,
                amount_lc, amount_usd, fx_rate, lc_fx_rate]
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

  measure: sum_amount_lc {
    type: sum
    sql: ${amount_lc} ;;
    label: "LC Amount"
    value_format_name: usd
    description: "Sum of Amount in Local Currency."
    drill_fields: [detail*]
  }

  measure: total_amount_usd {
    type: sum
    sql: ${amount_usd} ;;
    label: "USD Amount"
    value_format_name: negative_currency_value_format
    description: "Sum of Amount in USD"
    drill_fields: [detail*]
  }

  measure: sum_abs_amount_lc {
    type: sum
    sql: abs(${amount_lc}) ;;
    label: "LC Abs Amount"
    value_format_name: currency_value_format
    description: "Sum of Abs Amount in Local Currency."
    drill_fields: [detail*]
  }

  measure: total_abs_amount_usd {
    type: sum
    sql: abs(${amount_usd}) ;;
    label: "USD Abs Amount"
    value_format_name: currency_value_format
    description: "Sum of Abs Amount in USD"
    drill_fields: [detail*]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
