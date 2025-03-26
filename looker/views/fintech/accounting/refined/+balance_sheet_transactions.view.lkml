include: "../base/balance_sheet_transactions.view.lkml"
view: +balance_sheet_transactions {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrque Akio
## Created date:11/03/25;;
## Updated date:11/03/25;;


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
    fields: [
        transaction_id,
        journal_entry_id,
        account_name,
        account_type,
        account_description,
        subsidiary_name,
        transaction_type,
        account_number,
        transaction_year,
        usd_amount,
        transaction_date,
        reversal_date,
        posting_date
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  parameter: balance_as_of {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the balance sheet as of date"
  }


  dimension: is_balance_as_of {
    type: yesno
    sql:
      ${posting_raw} <= {% parameter balance_as_of %}
      and (${reversal_raw} > {% parameter balance_as_of %} or ${reversal_raw} is null) ;;
    description: "Use this field to select the balance sheet as of date"
  }

  dimension: first_account_number {
    type: string
    sql: left(${account_number}, 1) ;;
    description: "First number of the financial account"
  }
#}
#################
#--- MEASURES ---#
#################

#{


  measure: sum_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: ${usd_amount} ;;
    description: "Cumulative USD account balance as of the balance date, incorporating all journal entries (JE) and FX revaluations"
    drill_fields: [detail*]
  }

  measure: sum_deel_inc_accounts_receivable_intercompany_usd {
    type: sum
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql: iff(${transaction_subsidiary_name} = 'Deel Inc' and ${parent_account_number} = '130300',${usd_amount}, 0) ;;
    description: "ACCOUNTS RECEIVABLE- I/C"
    drill_fields: [detail*]
  }

  measure: sum_deel_inc_accounts_payable_intercompany_usd  {
    type: sum
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql: iff(${transaction_subsidiary_name} = 'Deel Inc' and ${parent_account_number} = '200200',${usd_amount}, 0) ;;
    description: "ACCOUNTS PAYABLES I/C"
    drill_fields: [detail*]
  }

  measure:  sum_deel_inc_vendor_receivable_client_usd {
    type: sum
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql: iff(${transaction_subsidiary_name} = 'Deel Inc' and ${parent_account_number} = '160100',${usd_amount}, 0) ;;
    description: "IC Receivable VENDOR CLIENT"
    drill_fields: [detail*]
  }

  measure: sum_deel_inc_related_parties_payable_usd  {
    type: sum
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql: iff(${transaction_subsidiary_name} = 'Deel Inc' and ${parent_account_number} = '200500',${usd_amount}, 0) ;;
    description: "Related Parties Payables"
    drill_fields: [detail*]
  }

  measure: sum_deel_inc_related_parties_receivable_usd {
    type: sum
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql: iff(${transaction_subsidiary_name} = 'Deel Inc' and ${parent_account_number} = '135000',${usd_amount}, 0) ;;
    description: "Related Parties Receivable  "
    drill_fields: [detail*]
  }

  measure:  net_deel_inc_intercompany {
    type: number
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql:
    ${sum_deel_inc_accounts_receivable_intercompany_usd}
    + ${sum_deel_inc_accounts_payable_intercompany_usd}
    + ${sum_deel_inc_vendor_receivable_client_usd}
    ;;
    description: ""
    drill_fields: [detail*]
  }


  measure: sum_account_receivable_130360 {
    type: sum
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql: iff(${account_number} = '130360',${usd_amount}, 0) ;;
    description: "ACCOUNTS RECEIVABLE- I/C : Deel US - Inc"
    drill_fields: [detail*]
  }

  measure: sum_account_payable_200260 {
    type: sum
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql: iff(${account_number} = '200260',${usd_amount}, 0) ;;
    description: "ACCOUNTS PAYABLES I/C : Deel US - Inc"
    drill_fields: [detail*]
  }

  measure:  net_ap_ac {
    type: number
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql:
    ${sum_account_receivable_130360}
    + ${sum_account_payable_200260}
    ;;
    description: ""
    drill_fields: [detail*]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
