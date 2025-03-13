include: "../base/balance_sheet_transactions.view.lkml"
view: +balance_sheet_transactions {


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
    fields: [
        transaction_id,
        journal_entry_id,
        account_name,
        account_type,
        account_description,
        subsidiary_name,
        transaction_type,
        account_number,
        transaction_year,
        usd_amount,
        transaction_date,
        reversal_date,
        posting_date
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  parameter: balance_as_of {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the balance sheet as of date"
  }


  dimension: is_balance_as_of {
    type: yesno
    sql:
      ${posting_raw} <= {% parameter balance_as_of %}
      and (${reversal_raw} > {% parameter balance_as_of %} or ${reversal_raw} is null) ;;
    description: "Use this field to select the balance sheet as of date"
  }

#}
#################
#--- MEASURES ---#
#################

#{


  measure: sum_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: ${usd_amount} ;;
    description: "Cumulative USD account balance as of the balance date, incorporating all journal entries (JE) and FX revaluations"
    drill_fields: [detail*]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
