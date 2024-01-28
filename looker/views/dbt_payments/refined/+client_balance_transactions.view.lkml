include: "/looker/views/dbt_payments/base/client_balance_transactions.view.lkml"
view: +client_balance_transactions {


##################
#---VIEW ADMIN---#
##################

## Owner:'Bohdan Karasov' ;;
## Created date: 01/23/24 ;;
## Updated date: 01/23/24 ;;
## Description: 'This view was designed to store client balance transactions' ;;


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
    fields: [currency, sum_amount_in_usd, sum_amount_out_usd, sum_amount_usd
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: interest_effective_days_number {
    type: number
    hidden: yes
    sql:  datediff('day', ${created_date}, getdate()) ;;
    description: "The number of days when the interest should be calculated"
  }

  dimension: days_currency {
    type: number
    hidden: yes
    sql: case when ${currency} in ('GBP', 'HKD', 'ILS', 'ZAR') then 365 else 360 end ;;
    description: "The number of days in year for daily interest calculation"
  }

#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_distinct_items {
    type: count_distinct
    sql:  ${item_id} ;;
    description: "Distinct count of item_id"
  }

  measure: count_distinct_organizations {
    type: count_distinct
    sql:  ${organization_id} ;;
    description: "Distinct count of organizations_id"
  }

  measure: sum_amount {
    type: sum
    precision: 2
    sql:  ${amount} ;;
    description: "Sum of the amount in the client balance transaction currency"
  }

  measure: sum_amount_in {
    type: sum
    precision: 2
    sql:  ${amount} ;;
    filters: [amount: ">=0"]
    description: "Sum of the money coming in to the client balance in the transaction currency"
  }

  measure: sum_amount_out {
    type: sum
    precision: 2
    sql:  ${amount} ;;
    filters: [amount: "<0"]
    description: "Sum of the money going out from the client balance in the transaction currency"
  }

  measure: sum_amount_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    sql:  ${amount_usd} ;;
    description: "Sum of the amount converted to USD"
    drill_fields: [detail*]
  }

  measure: sum_amount_in_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    sql:  ${amount_usd} ;;
    filters: [amount_usd: ">=0"]
    description: "Sum of the money coming in to the client balance converted to USD"
    drill_fields: [detail*]
  }

  measure: sum_amount_out_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
    sql:  ${amount_usd} ;;
    filters: [amount_usd: "<0"]
    description: "Sum of the money going out from the client balance converted to USD"
    drill_fields: [detail*]
  }

  # measure: projected_balance_revenue_usd {
  #   type: sum
  #   value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0.00,\"K\";$0.00"
  #   sql: ${amount_usd} * ${notional_credit_base_rate} / 100 / ${days_currency} * ${interest_effective_days_number} ;;
  #   description: "The projected revenue amount of USD if we invest additional balance in notional pool using JPM credit rates by currency"
  #   filters: [created_year: "this year"]
  #   drill_fields: [detail*]
  # }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
