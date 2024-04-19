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
  dimension: dbc_funding_source {
    type: string
    sql: case when ${type} = 'FEE_CREDIT' and ${amount} >= 0 then 'Prepaid Billing Granted'
              when ${type} = 'DEEL_CREDIT_FUNDING' and ${amount} >= 0 then 'CSM Granted'
              when ${type} = 'PREPAID_BILLING_FUNDING' and ${amount} >= 0 then 'Prepaid Billing Purchased'
              when ${amount} >= 0  then 'Undefined Source' end;;
    description: "Transforms transaction type to the human-readable definition: FEE_CREDIT = Prepaid Billing Granted, DEEL_CREDIT_FUNDING = CSM Granted, PREPAID_BILLING_FUNDING = Prepaid Billing Purchased"
  }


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
