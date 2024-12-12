include: "/looker/views/dbt_treasury/base/rpt_treasury_liquidity_daily_unpivot.view.lkml"
view: +rpt_treasury_liquidity_daily_unpivot {

##################
#---VIEW ADMIN---#
##################

## Owner: Antonin Janmot
## Created date: 2024-10-25
## Updated date: 2024-10-25

##################
#---PARAMETERS---#
##################

  parameter: deposit_values {
    type: unquoted
    description: "Parameter used to define deposit values we can expect to refund."
    default_value: "0.5"
    allowed_value: {
      label: "10%"
      value: "0.1"
    }
    allowed_value: {
      label: "20%"
      value: "0.2"
    }
    allowed_value: {
      label: "30%"
      value: "0.3"
    }
    allowed_value: {
      label: "40%"
      value: "0.4"
    }
    allowed_value: {
      label: "50%"
      value: "0.5"
    }
    allowed_value: {
      label: "60%"
      value: "0.6"
    }
    allowed_value: {
      label: "70%"
      value: "0.7"
    }
    allowed_value: {
      label: "80%"
      value: "0.8"
    }
    allowed_value: {
      label: "90%"
      value: "0.9"
    }
    allowed_value: {
      label: "100%"
      value: "1"
    }
  }

  parameter: ic_debt_values {
    type: unquoted
    description: "Parameter used to define percentage of ic holdings we can expect to payout."
    default_value: "0.8"
    allowed_value: {
      label: "10%"
      value: "0.1"
    }
    allowed_value: {
      label: "20%"
      value: "0.2"
    }
    allowed_value: {
      label: "30%"
      value: "0.3"
    }
    allowed_value: {
      label: "40%"
      value: "0.4"
    }
    allowed_value: {
      label: "50%"
      value: "0.5"
    }
    allowed_value: {
      label: "60%"
      value: "0.6"
    }
    allowed_value: {
      label: "70%"
      value: "0.7"
    }
    allowed_value: {
      label: "80%"
      value: "0.8"
    }
    allowed_value: {
      label: "90%"
      value: "0.9"
    }
    allowed_value: {
      label: "100%"
      value: "1"
    }
  }

  parameter: investment_values {
    type: unquoted
    default_value: "0"
    description: "Parameter used to define percentage of invested cash to be reported in our assets."
    allowed_value: {
      label: "0%"
      value: "0"
    }

    allowed_value: {
      label: "10%"
      value: "0.1"
    }

    allowed_value: {
      label: "20%"
      value: "0.2"
    }
    allowed_value: {
      label: "30%"
      value: "0.3"
    }
    allowed_value: {
      label: "40%"
      value: "0.4"
    }
    allowed_value: {
      label: "50%"
      value: "0.5"
    }
    allowed_value: {
      label: "60%"
      value: "0.6"
    }
    allowed_value: {
      label: "70%"
      value: "0.7"
    }
    allowed_value: {
      label: "80%"
      value: "0.8"
    }
    allowed_value: {
      label: "90%"
      value: "0.9"
    }
    allowed_value: {
      label: "100%"
      value: "1"
    }
  }

  parameter: pending_invoices_values {
    type: unquoted
    default_value: "0"
    description: "Parameter used to define percentage of pending invoice Deel is expecting to receive."
    allowed_value: {
      label: "0%"
      value: "0"
    }

    allowed_value: {
      label: "10%"
      value: "0.1"
    }

    allowed_value: {
      label: "20%"
      value: "0.2"
    }
    allowed_value: {
      label: "30%"
      value: "0.3"
    }
    allowed_value: {
      label: "40%"
      value: "0.4"
    }
    allowed_value: {
      label: "50%"
      value: "0.5"
    }
    allowed_value: {
      label: "60%"
      value: "0.6"
    }
    allowed_value: {
      label: "70%"
      value: "0.7"
    }
    allowed_value: {
      label: "80%"
      value: "0.8"
    }
    allowed_value: {
      label: "90%"
      value: "0.9"
    }
    allowed_value: {
      label: "100%"
      value: "1"
    }
  }
############
#---SETS---#
############

#{
#}

##################
#---DIMENSIONS---#
##################

  dimension: deposit_multiplier {
    label_from_parameter: deposit_values
    description: "Dimension for the deposit parameter."
    sql:
    {% if deposit_values._parameter_value == "0.1" %} 0.1
    {% elsif deposit_values._parameter_value == "0.2" %} 0.2
    {% elsif deposit_values._parameter_value == "0.3" %} 0.3
    {% elsif deposit_values._parameter_value == "0.4" %} 0.4
    {% elsif deposit_values._parameter_value == "0.5" %} 0.5
    {% elsif deposit_values._parameter_value == "0.6" %} 0.6
    {% elsif deposit_values._parameter_value == "0.7" %} 0.7
    {% elsif deposit_values._parameter_value == "0.8" %} 0.8
    {% elsif deposit_values._parameter_value == "0.9" %} 0.9
    {% elsif deposit_values._parameter_value == "1" %} 1
    {% else %} 0
    {% endif %}
    ;;
  }

  dimension: investment_multiplier {
    label_from_parameter: investment_values
    description: "Dimension for the investment parameter."
    sql:
    {% if investment_values._parameter_value == "0" %} 0
    {% elsif investment_values._parameter_value == "0.1" %} 0.1
    {% elsif investment_values._parameter_value == "0.2" %} 0.2
    {% elsif investment_values._parameter_value == "0.3" %} 0.3
    {% elsif investment_values._parameter_value == "0.4" %} 0.4
    {% elsif investment_values._parameter_value == "0.5" %} 0.5
    {% elsif investment_values._parameter_value == "0.6" %} 0.6
    {% elsif investment_values._parameter_value == "0.7" %} 0.7
    {% elsif investment_values._parameter_value == "0.8" %} 0.8
    {% elsif investment_values._parameter_value == "0.9" %} 0.9
    {% elsif investment_values._parameter_value == "1" %} 1
    {% else %} 0
    {% endif %}
    ;;
  }

  dimension: ic_holdings_multiplier {
    label_from_parameter: ic_debt_values
    description: "Dimension for the ic holding parameter."
    sql:
    {% if ic_debt_values._parameter_value == "0.1" %} 0.1
    {% elsif ic_debt_values._parameter_value == "0.2" %} 0.2
    {% elsif ic_debt_values._parameter_value == "0.3" %} 0.3
    {% elsif ic_debt_values._parameter_value == "0.4" %} 0.4
    {% elsif ic_debt_values._parameter_value == "0.5" %} 0.5
    {% elsif ic_debt_values._parameter_value == "0.6" %} 0.6
    {% elsif ic_debt_values._parameter_value == "0.7" %} 0.7
    {% elsif ic_debt_values._parameter_value == "0.8" %} 0.8
    {% elsif ic_debt_values._parameter_value == "0.9" %} 0.9
    {% elsif ic_debt_values._parameter_value == "1" %} 1
    {% else %} 0
    {% endif %}
    ;;
  }

  dimension: pending_invoices_multiplier {
    label_from_parameter: pending_invoices_values
    description: "Dimension for the pending invoice parameter."
    sql:
    {% if pending_invoices_values._parameter_value == "0.1" %} 0.1
    {% elsif pending_invoices_values._parameter_value == "0.2" %} 0.2
    {% elsif pending_invoices_values._parameter_value == "0.3" %} 0.3
    {% elsif pending_invoices_values._parameter_value == "0.4" %} 0.4
    {% elsif pending_invoices_values._parameter_value == "0.5" %} 0.5
    {% elsif pending_invoices_values._parameter_value == "0.6" %} 0.6
    {% elsif pending_invoices_values._parameter_value == "0.7" %} 0.7
    {% elsif pending_invoices_values._parameter_value == "0.8" %} 0.8
    {% elsif pending_invoices_values._parameter_value == "0.9" %} 0.9
    {% elsif pending_invoices_values._parameter_value == "1" %} 1
    {% else %} 0
    {% endif %}
    ;;
  }

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
#}

#################
#--- MEASURES ---#
#################
#{

  measure: sum_amount_usd {
    type:  sum
    label: "Entity Amount USD"
    value_format_name: currency_value_format
    description: "Amount USD for this given entity"
    sql: case
          when ${entity_name} = 'MEDIUM_LONG_TERM_INVESTMENTS' then ${TABLE}.amount_usd * ${investment_multiplier}
          when ${entity_name} = 'IC_BALANCE_USD' then ${TABLE}.amount_usd * ${ic_holdings_multiplier}
          when ${entity_name} = 'DEPOSIT_USD_RUNNING_BAL' then ${TABLE}.amount_usd * ${deposit_multiplier}
          when ${entity_name} = 'PENDING_INVOICE_PAYMENTS_USD' then ${TABLE}.amount_usd * ${pending_invoices_multiplier}
          else ${TABLE}.amount_usd
        end;;
  }
  measure:  sum_amount_with_sign_usd{
    type:  sum
    label: "Sum Amount with sign USD"
    value_format_name: currency_value_format
    description: "Amount for this given entity name. Is positive if representing holdings, negative if money owed."
    sql: case
          when ${entity_name} = 'MEDIUM_LONG_TERM_INVESTMENTS' then ${TABLE}.amount_with_sign_usd * ${investment_multiplier}
          when ${entity_name} = 'IC_BALANCE_USD' then ${TABLE}.amount_with_sign_usd * ${ic_holdings_multiplier}
          when ${entity_name} = 'DEPOSIT_USD_RUNNING_BAL' then ${TABLE}.amount_with_sign_usd * ${deposit_multiplier}
          when ${entity_name} = 'PENDING_INVOICE_PAYMENTS_USD' then ${TABLE}.amount_with_sign_usd * ${pending_invoices_multiplier}
          else ${TABLE}.amount_with_sign_usd
        end;;
  }

  measure:  sum_amount_in_million_with_sign_usd{
    type:  sum
    label: "Sum Amount in Million with Sign USD"
    value_format: "\"$\"0.00\" M\""
    description: "Amount for this given entity name. Is positive if representing holdings, negative if money owed."
    sql: case
          when ${entity_name} = 'MEDIUM_LONG_TERM_INVESTMENTS' then ${TABLE}.amount_with_sign_usd * ${investment_multiplier} / 1000000
          when ${entity_name} = 'IC_BALANCE_USD' then ${TABLE}.amount_with_sign_usd * ${ic_holdings_multiplier} / 1000000
          when ${entity_name} = 'DEPOSIT_USD_RUNNING_BAL' then ${TABLE}.amount_with_sign_usd * ${deposit_multiplier} / 1000000
          when ${entity_name} = 'PENDING_INVOICE_PAYMENTS_USD' then ${TABLE}.amount_with_sign_usd * ${pending_invoices_multiplier} / 1000000
          else ${TABLE}.amount_with_sign_usd / 1000000
        end;;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}

}
