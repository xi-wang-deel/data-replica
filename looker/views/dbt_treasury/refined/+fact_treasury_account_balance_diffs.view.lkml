include: "/looker/views/dbt_treasury/base/fact_treasury_account_balance_diffs.view.lkml"

view: +fact_treasury_account_balance_diffs {

##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{
#}

##################
#---DIMENSIONS---#
##################

#{

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: percentage_of_total {
    type: number
    group_label: "Custom Dimensions"
    value_format_name: percent_0
    description: "closing_balance_local_currency minus opening_balance_local_currency"
    sql: DIV0(${balance_diff},${close_open_diff}) ;;
  }

  dimension: diff_balance_at_and_current_date{
    type: number
    group_label: "Custom Dimensions"
    label: "Diff: Balance Date - Current Date"
    description: "difference between the Balance date and the current date"
    sql: datediff(day, ${balance_at_date}, current_date()) ;;
  }

  dimension: total_is_not_reconciled {
    type: number
    group_label: "Aggregation"
    description: "aggregated count of both incoming and outgoing transactions that have been not reconciled"
    sql: ${total_transactions} - ${total_is_reconciled};;
  }

  dimension: percentage_of_is_reconciled {
    type: number
    group_label: "Aggregation"
    value_format_name: percent_0
    description: "Total is reconceiled / Total Transactions"
    sql:DIV0(${total_is_reconciled},${total_transactions});;
  }

  dimension: is_end_of_month {
    type: yesno
    group_label: "Boolean"
    description: "Bool if the balance_at is the last day of month"
    sql: LAST_DAY(${balance_at_raw}) = ${balance_at_raw};;
  }

  dimension: is_balance_current_month {
    type: yesno
    group_label: "Boolean"
    description: "Bool if the balance_at is in current month"
    sql: date_trunc(month, ${balance_at_raw}) = date_trunc(month, current_date());;
  }

  dimension: is_active_balance {
    type: yesno
    group_label: "Boolean"
    description: "If account_status = 'Close', will show only balances before closing date"
    sql: iff(
          (${treasury_account.account_status} = 'Close' and ${balance_at_date} <= ${treasury_account.closing_date})
          or (${treasury_account.account_status} != 'Close' or ${treasury_account.account_status} is null),
          true,
          false);;
  }

  dimension: is_balance_diff_less_than_1 {
    type: string
    description: "Clusterization for balance_diff:
                      - balance_diff is null
                      - abs(balance_diff) < 1
                      - abs(balance_diff) >= 1"
    sql:
      case
        when ${balance_diff} is null then 'balance_diff is null'
        when abs(${balance_diff}) < 1 then 'abs(balance_diff) < 1'
        else 'abs(balance_diff) >= 1'
      end;;
  }

  dimension: day_balance_at {
    type: number
    group_label: "Custom Dimensions"
    description: "EXTRACT(day FROM ${balance_at_date})"
    sql: EXTRACT(day FROM ${balance_at_raw});;
  }

  dimension: same_day_filter {
    type: yesno
    group_label: "Boolean"
    description: "EXTRACT(day FROM ${balance_at_date}) <= EXTRACT(day FROM current_date())"
    sql: EXTRACT(day FROM ${balance_at_raw}) <= EXTRACT(day FROM current_date());;
  }

  dimension: currency_bucket {
    type: string
    description: "Buckets for USD, GBP, EUR and SEK currencies"
    sql: iff(${currency_code} in ('USD', 'GBP', 'EUR','SEK'), ${currency_code}, ' Others');;
  }

  dimension: is_autofill {
    type: yesno
    group_label: "Boolean"
    description: "Checks if it's autofill balance"
    sql: not(${closing_balance_usd_autofill} = ${closing_balance_usd});;
  }

  dimension: same_day_filter {
    type: yesno
    group_label: "Boolean"
    description: "EXTRACT(day FROM ${balance_at_date}) <= EXTRACT(day FROM current_date())"
    sql: EXTRACT(day FROM ${balance_at_raw}) <= EXTRACT(day FROM current_date());;
  }


#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_financial_account_id {
    type: count_distinct
    description: "Count distinct financial_account_id"
    sql:${financial_account_id} ;;
  }

  measure: count_not_reconceiled {
    type: sum
    group_label: "TMS transactions"
    description: "Sum of not reconciled transactions"
    sql:${total_is_not_reconciled} ;;
  }

# balances count
  measure: count_balances {
    type: count_distinct
    group_label: " Balances (count)"
    description: "iff(${is_balance_diff_less_than_1} = 'abs(balance_diff) < 1' 1, 0)"
    sql: ${balance_diff_id};;
  }

  measure: count_complete_balance_diff {
    type: sum
    label: "Count Complete Balance diff"
    group_label: " Balances (count)"
    description: "iff(${is_balance_diff_less_than_1} = 'abs(balance_diff) < 1' 1, 0)"
    sql: iff(${is_balance_diff_less_than_1} = 'abs(balance_diff) < 1', 1, 0);;
  }

  measure: count_not_complete_balance_diff {
    type: sum
    label: "Count Not Complete Balance diff"
    group_label: " Balances (count)"
    description: "iff(${is_balance_diff_less_than_1} in ('balance_diff is null', 'abs(balance_diff) >= 1')"
    sql: iff(${is_balance_diff_less_than_1} in ('balance_diff is null', 'abs(balance_diff) >= 1'), 1, 0);;
  }

  measure: count_not_null_opening_balance_local_currency {
    type: sum
    group_label: " Balances (count)"
    description: "Count of not null opening balances"
    value_format_name: decimal_0
    sql: iff(${opening_balance_local_currency} is not null, 1, 0) ;;
  }

  measure: count_not_null_closing_balance_local_currency {
    type: sum
    group_label: " Balances (count)"
    description: "Count of not null closing balances"
    value_format_name: decimal_0
    sql: iff(${closing_balance_local_currency} is not null, 1, 0) ;;
  }

  measure: pct_complete_balance_diff {
    type: number
    group_label: " Balances (count)"
    value_format_name: percent_1
    description: " ${count_balance_diff_less_than_1}/${count}"
    sql: ${count_complete_balance_diff}/${count};;
  }

  measure: pct_not_complete_balance_diff {
    type: number
    group_label: " Balances (count)"
    value_format_name: percent_1
    description: " ${count_balance_diff_less_than_1}/${count}"
    sql: ${count_not_complete_balance_diff}/${count};;
  }
# balances $
  measure: sum_opening_balance_local_currency {
    type: sum
    group_label: " Balances (USD/LC)"
    value_format_name: decimal_0
    description: "Sum of opening balance in local currency"
    sql: ${opening_balance_local_currency} ;;
  }

  measure: sum_closing_balance_local_currency {
    type: sum
    group_label: " Balances (USD/LC)"
    value_format_name: decimal_0
    description: "Sum of closing balance in local currency"
    sql: ${closing_balance_local_currency} ;;
  }

  measure: sum_closing_balance_usd_autofill {
    type: sum
    group_label: " Balances (USD/LC)"
    value_format_name: currency_value_format
    description: "Sum of closing balance in USD (autofill)"
    sql: ${closing_balance_usd_autofill} ;;
  }

  measure: count_not_null_closing_balance_local_currency {
    type: sum
    group_label: " Balances (USD/LC)"
    description: "Count of not null closing balances"
    value_format_name: decimal_0
    sql: iff(${closing_balance_local_currency} is not null, 1, 0) ;;
  }

# notional pool
  measure: sum_notional_pool_interest_usd {
    type: sum
    group_label: " Notional Pool"
    description: "sum of notional_pool_interest_usd"
    value_format_name: currency_value_format
    sql: ${notional_pool_interest_usd};;
  }

  measure: sum_credit_notional_pool_interest_usd {
    type: sum
    group_label: " Notional Pool"
    description: "sum of notional_pool_interest_usd > 0"
    value_format_name: currency_value_format
    sql: iff(${notional_pool_interest_usd}>0, ${notional_pool_interest_usd}, 0);;
  }

  measure: sum_debit_notional_pool_interest_usd {
    type: sum
    group_label: " Notional Pool"
    description: "EXTRACT(day FROM ${balance_at_date})"
    sql: EXTRACT(day FROM ${balance_at_raw});;
  }

  measure: sum_notional_pool_interest_usd {
    type: sum
    group_label: " Notional Pool"
    description: "sum of notional_pool_interest_usd"
    value_format_name: currency_value_format
    sql: ${notional_pool_interest_usd};;
  }

  measure: sum_credit_notional_pool_interest_usd {
    type: sum
    group_label: " Notional Pool"
    description: "sum of notional_pool_interest_usd > 0"
    value_format_name: currency_value_format
    sql: iff(${notional_pool_interest_usd}>0, ${notional_pool_interest_usd}, 0);;
  }

  measure: sum_debit_notional_pool_interest_usd {
    type: sum
    group_label: " Notional Pool"
    description: "sum of notional_pool_interest_usd < 0"
    value_format_name: currency_value_format
    sql: iff(${notional_pool_interest_usd}<0, ${notional_pool_interest_usd}, 0);;
  }

# funding
  measure: count_gp_eor_accounts_fundable {
    type: count_distinct
    group_label: " TMS Funding operations"
    description: "is_fundable_eor_gp_account = true"
    value_format_name: decimal_0
    sql: iff(${is_eor_gp_account_fundable} = 'Yes', ${financial_account_id}, null);;
  }

  measure: count_gp_eor_accounts_funded {
    type: count_distinct
    group_label: " TMS Funding operations"
    description: "is_eor_gp_account_funded = true"
    value_format_name: decimal_0
    sql: iff(${is_eor_gp_account_funded} = 'Yes', ${financial_account_id}, null);;
  }

  measure: pct_gp_eor_accounts_funded {
    type: number
    group_label: " TMS Funding operations"
    description: "is_eor_gp_account_funded / count_gp_eor_accounts_fundable"
    value_format_name: percent_2
    sql: div0(${count_gp_eor_accounts_funded}, ${count_gp_eor_accounts_fundable});;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}

}
