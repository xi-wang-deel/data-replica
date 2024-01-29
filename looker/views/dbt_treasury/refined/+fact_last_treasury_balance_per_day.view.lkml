include: "/looker/views/dbt_treasury/base/fact_last_treasury_balance_per_day.view.lkml"

view: +fact_last_treasury_balance_per_day {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-01-24
## Updated date: 2024-01-24


##################
#---PARAMETERS---#
##################

#{
  parameter: currency_selector {
    type: unquoted
    allowed_value: {
      label: "USD"
      value: "usd"
    }
    allowed_value: {
      label: "Local Currency"
      value: "lc"
    }
  }
#}

############
#---SETS---#
############

#{
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension_group: created {
    description: "the creation date of the balance"
  }

  dimension_group: date {
    group_label: "Balance Date"
    description: "calendar day"
  }

  dimension: balance_usd {
  }

  dimension: balance {
  }

  dimension: primary_key {
    description: "surrogate primary key"
    sql: concat(${date_raw}, ${balance_id}) ;;
    primary_key: yes
    hidden: yes
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: sum_balance_lc {
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${balance} ;;
  }

  measure: sum_balance_usd {
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${balance_usd} ;;
  }

  measure: difference_to_be_funded_lc {
    type: number
    value_format_name: million_thousand_value_format
    sql: ${forecasts.sum_amount} - ${sum_balance_lc} ;;
  }

  measure: difference_to_be_funded_usd {
    type: number
    value_format_name: million_thousand_value_format
    sql: ${forecasts.sum_amount_usd} - ${sum_balance_usd} ;;
  }

  measure: sum_investment_accounts {
    type: number
    value_format_name: million_thousand_value_format
    sql: case
         when  ${financial_account.account_use} in ('Savings')
               then sum(${balance_usd})
         else 0
         end;;
  }

  measure: sum_client_money {
    type: number
    value_format_name: million_thousand_value_format
    sql: case
         when  ${financial_account.account_use} in ('PSP')
               then sum(${balance_usd})
         else 0
         end;;
  }

  measure: start_balance {
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${balance} ;;
    filters: {
      field: balance_monthly_phase
      value: "First"
    }
  }

  measure: start_balance_usd {
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${balance_usd} ;;
    filters: {
      field: balance_monthly_phase
      value: "First"
    }
  }

  measure: end_balance {
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${balance} ;;
    filters: {
      field: balance_monthly_phase
      value: "Last"
    }
  }

  measure: end_balance_usd {
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${balance_usd} ;;
    filters: {
      field: balance_monthly_phase
      value: "Last"
    }
  }

  measure: delta_balance {
    type: number
    value_format_name: million_thousand_value_format
    sql: ifnull(${end_balance} -${start_balance},0) ;;
  }

  measure: delta_balance_usd {
    type: number
    value_format_name: million_thousand_value_format
    sql: ifnull(${end_balance_usd} -${start_balance_usd},0) ;;
  }

  measure: sum_balance_dynamic {
    type: number
    value_format_name: million_thousand_value_format
    sql: {% if currency_selector._parameter_value == 'usd' %}
            ${sum_balance_usd}
          {% elsif currency_selector._parameter_value == 'lc' %}
            ${sum_balance_lc}
          {% endif %} ;;
  }

  measure: difference_to_be_funded_dynamic {
    type: number
    value_format_name: million_thousand_value_format
    sql: {% if currency_selector._parameter_value == 'usd' %}
            ${difference_to_be_funded_usd}
          {% elsif currency_selector._parameter_value == 'lc' %}
            ${difference_to_be_funded_lc}
          {% endif %} ;;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
