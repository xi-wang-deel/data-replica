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
        memo,
        subsidiary_currency_amount,
        account_number,
        transaction_year,
        usd_amount,
        lc_amount,
        subsidiary_currency_amount,
        subsidiary_currency,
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

  parameter: pnl_from_date {
    type: date
    label: "PnL From date (>=)"
    group_label: "Date Filter Parameters"
    description: "Use this field to select the PnL from date"
  }

  parameter: pnl_to_date {
    type: date
    label: "PnL to date (<)"
    group_label: "Date Filter Parameters"
    description: "Use this field to select the PnL to date"
  }

  dimension: is_balance_as_of {
    type: yesno
    group_label: " Boolean - Financial Report"
    sql:
      ${posting_raw} <= {% parameter balance_as_of %}
      and (${reversal_raw} >= {% parameter balance_as_of %} or ${reversal_raw} is null) ;;
    description: "Use this field to select the balance sheet as of date"
  }

  dimension: is_pnl_valid_reversal { # for some reason, adding the reversal makes the result wrong for the PnL
    type: yesno
    sql:
      ${reversal_raw} > {% parameter pnl_to_date %}
      or ${reversal_raw} is null
      ;;
    description: "First number of the financial account"
  }

  dimension: is_pnl {
    type: yesno
    group_label: " Boolean - Financial Report"
    sql:
      ${posting_raw} >= {% parameter pnl_from_date %}
      and ${posting_raw} < {% parameter pnl_to_date %}
    ;;
    description: "Use this field to select the PnL date"
  }

  dimension: first_account_number {
    type: string
    sql: left(${account_number}, 1) ;;
    description: "First number of the financial account"
  }

  dimension: month_diff_posting_reversal {
    type: string
    sql: datediff('month', ${posting_raw}, ${reversal_raw}) ;;
    description: "Diff in months between the posting date and reversal date"
  }

  dimension: amount_usd_negative {
    type: number
    hidden: yes
    sql: ${usd_amount} * -1 ;;
    description: "amount_usd * -1 "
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

  measure: sum_lc_amount {
    type: sum
    value_format_name: decimal_0
    sql: ${lc_amount} ;;
    description: "Cumulative Local Currency account balance as of the balance date, incorporating all journal entries (JE) and FX revaluations"
    drill_fields: [detail*]
  }

  measure: sum_subsidiary_currency_amount {
    type: sum
    value_format_name: decimal_0
    sql: ${subsidiary_currency_amount} ;;
    description: "Cumulative Subsidiary Currency account balance as of the balance date, incorporating all journal entries (JE) and FX revaluations"
    drill_fields: [detail*]
  }

  measure: sum_deel_inc_accounts_receivable_intercompany_usd {
    type: sum
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql: iff(${transaction_subsidiary_name} = 'Deel Inc' and ${parent_account_number} = '130300',${amount_usd_negative}, 0) ;;
    description: "ACCOUNTS RECEIVABLE- I/C"
    drill_fields: [detail*]
  }

  measure: sum_deel_inc_accounts_payable_intercompany_usd  {
    type: sum
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql: iff(${transaction_subsidiary_name} = 'Deel Inc' and ${parent_account_number} = '200200',${amount_usd_negative}, 0) ;;
    description: "ACCOUNTS PAYABLES I/C"
    drill_fields: [detail*]
  }

  measure:  sum_deel_inc_vendor_receivable_client_usd {
    type: sum
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql: iff(${transaction_subsidiary_name} = 'Deel Inc' and ${parent_account_number} = '160100',${amount_usd_negative}, 0) ;;
    description: "IC Receivable VENDOR CLIENT"
    drill_fields: [detail*]
  }

  measure: sum_deel_inc_related_parties_payable_usd  {
    type: sum
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql: iff(${transaction_subsidiary_name} = 'Deel Inc' and ${parent_account_number} = '200500',${amount_usd_negative}, 0) ;;
    description: "Related Parties Payables"
    drill_fields: [detail*]
  }

  measure: sum_deel_inc_related_parties_receivable_usd {
    type: sum
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql: iff(${transaction_subsidiary_name} = 'Deel Inc' and ${parent_account_number} = '135000',${amount_usd_negative}, 0) ;;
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
    + ${sum_deel_inc_related_parties_payable_usd}
    + ${sum_deel_inc_related_parties_receivable_usd}
    ;;
    description: "
      sum_deel_inc_accounts_receivable_intercompany_usd
    + sum_deel_inc_accounts_payable_intercompany_usd
    + sum_deel_inc_vendor_receivable_client_usd
    + sum_deel_inc_related_parties_payable_usd
    + sum_deel_inc_related_parties_receivable_usd"
    drill_fields: [detail*]
  }

  measure: sum_account_receivable_130360 {
    type: sum
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql: iff(${account_number} = '130360',${amount_usd_negative}, 0) ;;
    description: "ACCOUNTS RECEIVABLE- I/C : Deel US - Inc"
    drill_fields: [detail*]
  }

  measure: sum_account_payable_200260 {
    type: sum
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql: iff(${account_number} = '200260',${amount_usd_negative}, 0) ;;
    description: "ACCOUNTS PAYABLES I/C : Deel US - Inc"
    drill_fields: [detail*]
  }

  measure: sum_related_parties_receivable_135003 {
    type: sum
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql: iff(${account_number} = '135003',${amount_usd_negative}, 0) ;;
    description: "Related Parties Receivable : Deel Inc"
    drill_fields: [detail*]
  }

  measure: sum_related_parties_payable_200503 {
    type: sum
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql: iff(${account_number} = '200503',${amount_usd_negative}, 0) ;;
    description: "Related Parties Payables : Deel Inc"
    drill_fields: [detail*]
  }

  measure:  net_ap_ac {
    type: number
    group_label: " Intercompany Elimitation Report"
    value_format_name: decimal_0
    sql:
    ${sum_account_receivable_130360}
    + ${sum_account_payable_200260}
    + ${sum_related_parties_receivable_135003}
    + ${sum_related_parties_payable_200503}
    ;;
    description: "sum_account_receivable_130360
    + sum_account_payable_200260
    + sum_related_parties_receivable_135003
    + sum_related_parties_payable_200503"
    drill_fields: [detail*]
  }

  measure: pnl_standard_balance_usd {
    type: sum
    group_label: " PnL"
    value_format_name: decimal_0
    sql: iff(${transaction_type} = 'je_standard',${usd_amount}, 0) ;;
    description: ""
    drill_fields: [detail*]
  }

  measure: pnl_standard_balance_usd {
    type: sum
    group_label: " PnL"
    value_format_name: decimal_0
    sql:
    iff(
      ${transaction_type} = 'je_standard',
      ${usd_amount},
      0
    )
    ;;
    description: ""
    drill_fields: [detail*]
  }

  measure: pnl_reversal_balance_usd {
    type: sum
    group_label: " PnL"
    value_format_name: decimal_0
    sql:
      iff(
        ${transaction_type} = 'je_reversal',
        ${usd_amount},
        0
        ) ;;
    description: ""
    drill_fields: [detail*]
  }

  measure: pnl_fx_reevaluation_balance_usd {
    type: sum
    group_label: " PnL"
    value_format_name: decimal_0
    sql:
    iff(
      ${transaction_type} in
        ('fx_reevaluation_standard', 'fx_reevaluation_reversal') ,
      ${usd_amount},
      0) ;;
    description: ""
    drill_fields: [detail*]
  }

  measure: data_freshness {
    type: min
    group_label: "Metadata"
    description: "Data freshness calculated based on the most recent Fivetran sync time, in hours"
    value_format_name: decimal_1
    sql: datediff(minute, ${TABLE}._fivetran_synced, CURRENT_TIMESTAMP()) / 60 ;;
  }
  
  measure: usd_to_subsidiary_ratio {
    type: number
    group_label: "FX Ratios"
    sql: round(div0(${sum_usd_amount}, ${sum_subsidiary_currency_amount}), 6) ;;
    description: "Ratio of USD amount to subsidiary currency amount"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
