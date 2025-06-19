view: balance_sheet {
  sql_table_name:
   -- if dev -- dev_analytics.accounting.balance_sheet
   -- if prod -- analytics.accounting.balance_sheet
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:03/11/25;;
## Updated date:03/11/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    hidden: yes
    description: "Surrogate key with unique combination of fields"
  }

  dimension: account_number {
    type: string
    sql: ${TABLE}.account_number ;;
    description: "NetSuite account number"
  }

  dimension: account_description {
    type: string
    sql: ${TABLE}.account_description ;;
    description: "Netsuite account description"
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}.account_name ;;
    description: "Netsuite account name"
  }

  dimension: account_type {
    type: string
    sql: ${TABLE}.account_type ;;
    description: "Netsuite account type"
  }

  dimension: transaction_subsidiary_name {
    type: string
    sql: ${TABLE}.transaction_subsidiary_name ;;
    description: "Netsuite transaction subsidiary name"
  }

  dimension: je_standard_balance_usd {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.je_standard_balance_usd ;;
    description: "Cumulative USD balance from standard journal entries up to the balance date"
  }

  dimension: je_reversal_balance_usd {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.je_reversal_balance_usd ;;
    description: "Cumulative USD balance from reversal journal entries up to the balance date"
  }

  dimension: fx_reevaluation_standard_balance_usd {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.fx_reevaluation_standard_balance_usd ;;
    description: "Cumulative USD balance from standard FX revaluation entries (excluding reversals) up to the balance date"
  }

  dimension: fx_reevaluation_reversal_balance_usd {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.fx_reevaluation_reversal_balance_usd ;;
    description: "USD amount reversed due to FX revaluation, accumulated up to the balance date"
  }

  dimension: account_balance_usd {
    type: number
    value_format_name: decimal_1
    sql: ${TABLE}.account_balance_usd ;;
    description: "Cumulative USD account balance as of the balance date, incorporating all journal entries (JE) and FX revaluations"
  }

  dimension_group: balance {
    type: time
    timeframes: [
      raw,
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.balance_date ;;
    description: "Reference balance date, set as the last day of the month."
  }
#}

}
