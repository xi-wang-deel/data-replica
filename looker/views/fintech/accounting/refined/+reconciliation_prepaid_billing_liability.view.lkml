include: "../base/reconciliation_prepaid_billing_liability.view.lkml"

view: +reconciliation_prepaid_billing_liability {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Henrique Akio' ;;``
## Description:'';;

#}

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

  dimension: is_date_within_parameters {
    type: yesno
    sql: (${paid_date} is not null and
          coalesce({% parameter min_date_parameter %} <= ${paid_date}, true) and
          coalesce({% parameter max_date_parameter %} > ${paid_date}, true)) ;;
    hidden: yes
    description: "Is the deposit Date within the Min/Max Date Parameters."
  }

  dimension: is_ns_date_within_parameters {
    type: yesno
    sql: (${ns_posting_date} is not null and
          coalesce({% parameter min_date_parameter %} <= ${ns_posting_date}, true) and
          coalesce({% parameter max_date_parameter %} > ${ns_posting_date}, true)) ;;
    hidden: yes
    description: "Is the NS Date within the Min/Max Date Parameters."
  }

  dimension: date_filter {
    type: yesno
    group_label: "Date Filter Field"
    sql:
      ${is_date_within_parameters} or ${is_ns_date_within_parameters} ;;
    description: "If either deposit date or NS Date are within the Min/Max Date Parameters."
  }

  dimension: date_category {
    type: string
    group_label: "Date Filter Field"
    sql:
      case
        when ${is_ns_date_within_parameters} = true and ${is_date_within_parameters} = true then 'ns_within_date_range'
        when ${is_ns_date_within_parameters} = true and ${is_date_within_parameters} = false then 'ns_within_date_range'
        when ${is_ns_date_within_parameters} = false and ${is_date_within_parameters} = true then 'only_platform_within_date_range'
        when ${is_ns_date_within_parameters} = false and ${is_date_within_parameters} = false then 'outside_date_range'
      end
      ;;
    description: "If platform date is and NS Date are within the Min/Max Date Parameters."
  }

  dimension: date_subcategory {
    type: string
    group_label: "Date Filter Field"
    sql:
      case
        when ${is_ns_date_within_parameters} = true and ${is_date_within_parameters} = true then 'both_dates_within_range'
        when ${is_ns_date_within_parameters} = true and ${is_date_within_parameters} = false then 'only_ns_within_date_range'
        when ${is_ns_date_within_parameters} = false and ${is_date_within_parameters} = true then 'only_platform_within_date_range'
        when ${is_ns_date_within_parameters} = false and ${is_date_within_parameters} = false then 'outside_date_range'
      end
      ;;
    description: "If platform date is and NS Date are within the Min/Max Date Parameters."
  }

#}

##################
#------SETS------#
##################

#{
## Add issued date and paid date
  set: detail {
    fields: [
        unique_key,
        invoice_id,
        reconciliation_id,
        ns_journal_entry_id,
        ns_transaction_id,
        source,
        ns_external_id_prefix,
        match_case_type,
        match_case_subtype,
        amount_usd,
        amount_lc,
        ns_amount_usd,
        ns_amount_lc,
        diff_lc,
        diff_usd,
        ns_transaction_date,
        ns_posting_date,
        tms_transaction_date,
        paid_date,
        money_received_date,
        issued_date,
        ns_journal_entry_id_array,
        ns_reconciliation_id_array,
        ns_transaction_id_array
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: ns_transaction_type {
    type: string
    sql: iff(${amount_lc} > 0, 'credit', 'debit') ;;
    description: "NS Transaction type"
  }

#}

##################
#----MEASURES----#
##################

#{
  measure: count {
    type: count_distinct
    value_format_name: decimal_0
    sql: ${unique_key} ;;
    description: "Count of model lines"
    drill_fields: [detail*]
  }

  measure: count_reconciliations {
    type: count_distinct
    value_format_name: decimal_0
    sql: ${reconciliation_id} ;;
    description: "Count of reconciliations"
    drill_fields: [detail*]
  }

  measure: sum_ns_lc_amount {
    type: sum
    value_format_name: decimal_0
    sql: ${ns_amount_lc} ;;
    description: "Local currency amount recorded in Netsuite"
    drill_fields: [detail*]
  }

  measure: sum_diff_lc {
    type: sum
    value_format_name: decimal_0
    sql: ${diff_lc} ;;
    description: "Difference in local currency between pay-in revenue and Netsuite records"
    drill_fields: [detail*]
  }

  measure: sum_ns_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: ${ns_amount_usd} ;;
    description: "USD amount recorded in Netsuite"
    drill_fields: [detail*]
  }

  measure: sum_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: ${amount_usd} ;;
    description: "USD amount recorded in platform"
    drill_fields: [detail*]
  }

  measure: sum_diff_usd {
    type: sum
    value_format_name: decimal_0
    sql: ${diff_usd} ;;
    description: "Difference in USD between prepaid billing and Netsuite records"
    drill_fields: [detail*]
  }

  measure: sum_abs_diff_usd {
    type: sum
    value_format_name: decimal_0
    sql: abs(${diff_usd}) ;;
    description: "Difference in USD between prepaid billing and Netsuite records"
    drill_fields: [detail*]
  }

#}

}
