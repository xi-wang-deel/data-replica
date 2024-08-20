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

  measure: amd_currency_usd_amount {
    type: sum
    label: "AMD USD Amount"
    value_format_name: currency_value_format
    sql:case
         when  ${currency} in ('AMD') and ${balance_monthly_phase} in ('Last')
               then (${balance_usd})
         else 0
         end;;
  }

  measure: all_currency_usd_amount {
    type: sum
    label: "ALL USD Amount"
    value_format_name: currency_value_format
    sql:case
         when  ${currency} in ('ALL') and ${balance_monthly_phase} in ('Last')
               then (${balance_usd})
         else 0
         end;;
  }

  measure: bam_currency_usd_amount {
    type: sum
    label: "BAM USD Amount"
    value_format_name: currency_value_format
    sql:case
         when  ${currency} in ('BAM') and ${balance_monthly_phase} in ('Last')
               then (${balance_usd})
         else 0
         end;;
  }

  measure: irn_currency_usd_amount {
    type: sum
    label: "IRN USD Amount"
    value_format_name: currency_value_format
    sql:case
         when  ${currency} in ('INR') and ${balance_monthly_phase} in ('Last')
               then (${balance_usd})
         else 0
         end;;
  }

  measure: idr_currency_usd_amount {
    type: sum
    label: "IDR USD Amount"
    value_format_name: currency_value_format
    sql:case
         when  ${currency} in ('IDR') and ${balance_monthly_phase} in ('Last')
               then (${balance_usd})
         else 0
         end;;
  }

  measure: php_currency_usd_amount {
    type: sum
    label: "PHP USD Amount"
    value_format_name: currency_value_format
    sql:case
         when  ${currency} in ('PHP') and ${balance_monthly_phase} in ('Last')
               then (${balance_usd})
         else 0
         end;;
  }

  measure: twd_currency_usd_amount {
    type: sum
    label: "TWD USD Amount"
    value_format_name: currency_value_format
    sql:case
         when  ${currency} in ('TWD') and ${balance_monthly_phase} in ('Last')
               then (${balance_usd})
         else 0
         end;;
  }

  measure: krw_currency_usd_amount {
    type: sum
    label: "KRW USD Amount"
    value_format_name: currency_value_format
    sql:case
         when  ${currency} in ('KRW') and ${balance_monthly_phase} in ('Last')
               then (${balance_usd})
         else 0
         end;;
  }

  measure: rwf_currency_usd_amount {
    type: sum
    label: "RWF USD Amount"
    value_format_name: currency_value_format
    sql:case
         when  ${currency} in ('RWF') and ${balance_monthly_phase} in ('Last')
               then (${balance_usd})
         else 0
         end;;
  }

  measure: cop_currency_usd_amount {
    type: sum
    label: "COP USD Amount"
    value_format_name: currency_value_format
    sql:case
         when  ${currency} in ('COP') and ${balance_monthly_phase} in ('Last')
               then (${balance_usd})
         else 0
         end;;
  }

  measure: bob_currency_usd_amount {
    type: sum
    label: "BOB USD Amount"
    value_format_name: currency_value_format
    sql:case
         when  ${currency} in ('BOB') and ${balance_monthly_phase} in ('Last')
               then (${balance_usd})
         else 0
         end;;
  }

  measure: ars_currency_usd_amount {
    type: sum
    label: "ARS USD Amount"
    value_format_name: currency_value_format
    sql:case
         when  ${currency} in ('ARS') and ${balance_monthly_phase} in ('Last')
               then (${balance_usd})
         else 0
         end;;
  }

  measure: brl_currency_usd_amount {
    type: sum
    label: "BRL USD Amount"
    value_format_name: currency_value_format
    sql:case
         when  ${currency} in ('BRL') and ${balance_monthly_phase} in ('Last')
               then (${balance_usd})
         else 0
         end;;
  }

  measure: rub_currency_usd_amount {
    type: sum
    label: "RUB USD Amount"
    value_format_name: currency_value_format
    sql:case
         when  ${currency} in ('RUB') and ${balance_monthly_phase} in ('Last')
               then (${balance_usd})
         else 0
         end;;
  }

  measure: cny_currency_usd_amount {
    type: sum
    label: "CNY USD Amount"
    value_format_name: currency_value_format
    sql:case
         when  ${currency} in ('CNY') and ${balance_monthly_phase} in ('Last')
               then (${balance_usd})
         else 0
         end;;
  }

  measure: uah_currency_usd_amount {
    type: sum
    label: "UAH USD Amount"
    value_format_name: currency_value_format
    sql:case
         when  ${currency} in ('UAH') and ${balance_monthly_phase} in ('Last')
               then (${balance_usd})
         else 0
         end;;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
