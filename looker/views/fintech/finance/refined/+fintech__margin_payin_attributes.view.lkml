include: "../base/fintech__margin_payin_attributes.view.lkml"

view: +fintech__margin_payin_attributes {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2025-02-19
## Updated date: 2025-02-19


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

#}

#################
#--- MEASURES ---#
#################

#{
  measure: sum_provider_fee_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${provider_fee_usd} ;;
    description: "Provider fee in USD, for card transactions"
  }

  measure: sum_issuing_bank_fee_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${issuing_bank_fee_usd} ;;
    description: "Issuing bank fee in USD, for card transactions"
  }

  measure: sum_scheme_card_fee_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${scheme_card_fee_usd} ;;
    description: "Scheme Card fee in USD, for card transactions"
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}

}
