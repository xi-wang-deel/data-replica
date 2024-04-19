include: "/looker/views/dbt_payments/base/fact_fee_balance_transactions.view.lkml"
view: +fact_fee_balance_transactions  {


##################
#---VIEW ADMIN---#
##################

## Owner:'Bohdan Karasov' ;;
## Created date: 04/19/24 ;;
## Updated date: 04/19/24  ;;
## Description: 'This view was designed to store client Deel billing credit transactions' ;;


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
    fields: [ organization_id, fee_balance_transaction_id, invoice_id , type, created_date, canceled_date, amount
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################



#################
#--- MEASURES ---#
#################



  measure: sum_amount {
    type: sum
    precision: 2
    sql:  ${amount} ;;
    filters: [canceled_date: "null"]
    value_format_name: usd
    drill_fields: [detail*]
    description: "Sum of the amount to get clients billing credit balance (credits/funding is positive & debits/utilization is negative) excluding cancelled transactions"
  }



}
