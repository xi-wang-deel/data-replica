include: "/looker/views/dbt_finance/base/rpt_deposit_reconciliations.view.lkml"
view: +rpt_deposit_reconciliations {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date:10/25/24;;
## Updated date:10/25/24;;


##################
#---PARAMETERS---#
##################

#{
  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  parameter: min_date_parameter {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the minimum date to include."
  }

  parameter: max_date_parameter {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the minimum date to include."
  }
#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
        invoice_id,
        ns_invoice_id,
        ns_journal_entry_id,
        contract_id,
        ns_account_number,
        source,
        type,
        transaction_type,
        ns_created_by_email,
        transaction_type,
        deposit_currency,
        ns_currency,
        lc_amount,
        usd_amount,
        ns_lc_amount,
        ns_usd_amount,
        diff_lc,
        diff_usd,
        match_case_description,
        transacted_date,
        ns_transaction_date
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: is_deposit_date_within_parameters {
    type: yesno
    sql: (${transacted_date} is not null and
          coalesce({% parameter min_date_parameter %} <= ${transacted_date}, true) and
          coalesce({% parameter max_date_parameter %} >= ${transacted_date}, true)) ;;
    hidden: yes
    description: "Is the deposit Date within the Min/Max Date Parameters."
  }

  dimension: is_ns_date_within_parameters {
    type: yesno
    sql: (${ns_transaction_date} is not null and
          coalesce({% parameter min_date_parameter %} <= ${ns_transaction_date}, true) and
          coalesce({% parameter max_date_parameter %} >= ${ns_transaction_date}, true)) ;;
    hidden: yes
    description: "Is the NS Date within the Min/Max Date Parameters."
  }

  dimension: date_filter {
    type: yesno
    group_label: "Date Filter Field"
    sql:
      ${is_deposit_date_within_parameters} or ${is_ns_date_within_parameters} ;;
    description: "If either deposit date or NS Date are within the Min/Max Date Parameters."
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: total_lc_amount {
    type: sum
    sql: ${lc_amount} ;;
    value_format_name: decimal_0
    description: "Total local currency amount from the deposit"
    drill_fields: [detail*]
  }

  measure: total_usd_amount {
    type: sum
    sql: ${usd_amount} ;;
    value_format_name: usd_0
    description: "Total USD amount of the deposit, calculated using NetSuite amounts when available"
    drill_fields: [detail*]
  }

  measure: total_ns_lc_amount {
    type: sum
    sql: ${ns_lc_amount} ;;
    value_format_name: decimal_0
    description: "Total local currency amount from NetSuite transaction lines"
    drill_fields: [detail*]
  }

  measure: total_ns_usd_amount {
    type: sum
    sql: ${ns_usd_amount} ;;
    value_format_name: usd_0
    description: "Total USD amount from NetSuite transaction lines"
    drill_fields: [detail*]
  }

  measure: total_diff_lc {
    type: sum
    group_label: " Diff"
    sql: ${diff_lc} ;;
    value_format_name: decimal_0
    description: "Total difference between deposit lc_amount and ns_lc_amount"
    drill_fields: [detail*]
  }

  measure: total_diff_usd {
    type: sum
    group_label: " Diff"
    sql: ${diff_usd} ;;
    value_format_name: usd_0
    description: "Total difference between deposit usd_amount and ns_usd_amount"
    drill_fields: [detail*]
  }

  measure: total_abs_diff_usd {
    type: sum
    group_label: " Diff"
    sql: abs(${diff_usd}) ;;
    value_format_name: usd_0
    description: "Total difference between deposit usd_amount and ns_usd_amount"
    drill_fields: [detail*]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
