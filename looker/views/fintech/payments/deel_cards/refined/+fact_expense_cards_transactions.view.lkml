include: "../base/fact_expense_cards_transactions.view.lkml"
view: +fact_expense_cards_transactions {


  ##################
  #---VIEW ADMIN---#
  ##################

  ## Owner:'Marc Ballbé' ;;
  ## Created date: 2025-03-25 ;;
  ## Updated date: 2025-03-25 ;;
  ## Description: 'This view contains information about the payment issues raised, the original payment and the corresponding recalls and provisional credit transactions (if there are any)' ;;


  ############
  #---SETS---#
  ############

  #{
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

  measure: count_pay_in_transactions {
    type: count_distinct
    sql: case when ${transaction_type} = 'pay_in' then ${transaction_id} end ;;
    description: "Count of Pay In transactions"
  }

  measure: count_pay_out_transactions {
    type: count_distinct
    sql: case when ${transaction_type} = 'pay_out' then ${transaction_id} end ;;
    description: "Count of Pay Out transactions"
  }

  measure: sum_pay_in_amount_usd {
    type: sum
    sql: case when ${transaction_type} = 'pay_in' then ${amount_usd} end ;;
    description: "Sum of Pay In amount in USD"
    value_format_name: usd_0
  }

  measure: sum_pay_out_amount_usd {
    type: sum
    sql: case when ${transaction_type} = 'pay_out' then ${amount_usd} end ;;
    description: "Sum of Pay Out amount in USD"
    value_format_name: usd_0
  }

  #}

}
