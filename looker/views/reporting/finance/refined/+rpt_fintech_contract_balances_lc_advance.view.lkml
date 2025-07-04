include: "../base/rpt_fintech_contract_balances_lc_advance.view.lkml"
view: +rpt_fintech_contract_balances_lc_advance {


##################
#---VIEW ADMIN---#
##################

## Owner: Mattia Bolognesi
## Created date:04/07/25;;
## Updated date:04/07/25;;

##################
#---PARAMETERS---#
##################

#{
    dimension: transaction_type_dynamic {
        type: string
        sql:
            case
                when {% parameter transaction_type %} = 'advance_in' then ${transaction_type}
                when {% parameter transaction_type %} = 'advance_out' then ${transaction_type}
            end ;;
        description: "Dimension controlled by parameter transaction_type"
    }
    dimension: transaction_subtype_dynamic {
        type: string
        sql:
            case
                when {% parameter transaction_subtype %} = 'lc_pair advance_in' then ${transaction_subtype}
                when {% parameter transaction_subtype %} = 'lc_pair advance_out' then ${transaction_subtype}
            end ;;
        description: "Dimension controlled by parameter transaction_subtype"
    }
#}

############
#---SETS---#
############
#{
#}

#################
#--- MEASURES ---#
#################

#{
    measure: total_amount_local_currency {
        type: sum
        sql: ${amount_local_currency} ;;
        group_label: " Amounts"
        description: "Total amount in local currency"
        value_format_name: currency_value_format
    }

    measure: total_amount_usd {
        type: sum
        sql: ${amount_usd} ;;
        group_label: " Amounts"
        description: "Total amount in USD"
        value_format_name: currency_value_format
    }

    measure: count_transactions {
        type: count_distinct
        sql: ${transaction_id} ;;
        group_label: " IDs"
        description: "Count of unique transaction IDs"
        value_format_name: decimal_0
    }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}