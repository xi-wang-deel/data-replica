view: rpt_fintech_contract_balances_lc_advance {
  sql_table_name: 
    -- if dev -- dev_analytics.rpt_finance.rpt_fintech_contract_balances_lc_advance
    -- if prod -- analytics.rpt_finance.rpt_fintech_contract_balances_lc_advance
    ;;

  ##################
  #---VIEW ADMIN---#
  ##################

  #{
  
  ## Owner:'MATTIA_BOLOGNESI' ;;
  ## Created date:04/07/25;;
  ## Updated date:04/07/25;;
  ## Description:'
    # This reporting model captures all LC Pair Advance In and Advance Out transactions, with the logic to identify if the advance is single or multiple
    # It is used to analyze the balances of LC advances in the fintech context';;

  #}

  ##################
  #---DIMENSIONS---#
  ##################

  #{

    dimension: transaction_id {
      type: string
      primary_key: yes
      group_label: " IDs"
      sql: ${TABLE}.transaction_id ;;
      description: "Transaction ID"
    }

    dimension: transaction_type {
      type: string
      group_label: " Transaction Type"
      sql: ${TABLE}.transaction_type ;;
      description: "Type of transaction, e.g., 'advance_in', 'advance_out'"
    }

    dimension: transaction_subtype {
      type: string
      group_label: " Transaction Subtype"
      sql: ${TABLE}.transaction_subtype ;;
      description: "Subtype of transaction, e.g., 'lc_pair advance_in', 'lc_pair advance_out'"
    }

    dimension: transaction_currency {
      type: string
      group_label: " Currency"
      sql: ${TABLE}.transaction_currency ;;
      description: "Currency of the transaction, e.g., 'USD', 'EUR'"
    }

    dimension: amount_local_currency {
      type: number
      group_label: " Amounts"
      sql: ${TABLE}.amount_local_currency ;;
      description: "Amount in local currency"
    }

    dimension: amount_usd {
      type: number
      group_label: " Amounts"
      sql: ${TABLE}.amount_usd ;;
      description: "Amount in USD"
    }

    dimension: amount_single_advance {
      type: number
      group_label: " Amounts"
      sql: ${TABLE}.amount_isa ;;
      description: "Amount for single advance transactions"
    }

    dimension: amount_in_out {
      type: number
      group_label: " Amounts"
      sql: ${TABLE}.amount_aiol;;
      description: "Amount for in/out transactions"
    }

    dimension: is_single_advance {
      type: yesno
      group_label: " Logic"
      sql: ${TABLE}.is_single_advance ;;
      description: "Indicates if the transaction is a single advance"
    }

    dimension: lc_pair_advance_in {
      type: string
      group_label: " Logic"
      sql: ${TABLE}.lc_pair_advance_in ;;
      description: "Indicates if the transaction LC pair advance in"
    }

    dimension: lc_pair_advance_out {
      type: string
      group_label: " Logic"
      sql: ${TABLE}.lc_pair_advance_out ;;
      description: "Indicates the transaction LC pair advance out"
    }
  #}

}

