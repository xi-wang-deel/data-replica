include: "../base/reconciliation_revenue_parent_invoices.view.lkml"

view: +reconciliation_revenue_parent_invoices {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Henrique Akio' ;;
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

  parameter: snapshot_date_parameter {
    type: date
    group_label: "Snapshot Parameters"
    description: "Use this field to select the snapshot date"
  }

  parameter: report_type_parameter {
    type: string
    default_value: "live"
    allowed_value: {
      label: "live"
      value: "live"
    }
    allowed_value: {
      label: "snapshot"
      value: "snapshot"
    }
    group_label: "Snapshot Parameters"
    description: "Indicates if data are coming from live or snapshots."
  }

  dimension: is_date_within_parameters {
    type: yesno
    sql: (${invoice_paid_date} is not null and
          coalesce({% parameter min_date_parameter %} <= ${invoice_paid_date}, true) and
          coalesce({% parameter max_date_parameter %} > ${invoice_paid_date}, true)) ;;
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

  dimension: is_snapshot_record_eligible {
    type: yesno
    description: "Describes if the snapshot filter is eligible."
    group_label: "Snapshot Booleans"
    sql: ({% parameter report_type_parameter %} = 'snapshot'
            and {% parameter snapshot_date_parameter %} >= ${dbt_valid_from_raw}
            and (${dbt_valid_to_raw} is null or {% parameter snapshot_date_parameter %} < ${dbt_valid_to_raw})) ;;
  }

  dimension: is_snapshot_filter_active {
    type: yesno
    description: "Filter to define if the snapshot filter is active"
    group_label: "Snapshot Booleans"
    sql: case
            when {% parameter report_type_parameter %} = 'live' and ${report_type} = 'live' then true
            when {% parameter report_type_parameter %} = 'snapshot' and ${is_snapshot_record_eligible} then true
         end ;;
  }

  measure: min_from_snapshot_raw {
    type: date_time
    description: "Minimum snapshot date"
    group_label: "Snapshot Timestamps"
    sql: min(${dbt_valid_from_raw}) ;;
  }

  measure: max_from_snapshot_raw {
    type: date_time
    description: "Minimum snapshot date"
    group_label: "Snapshot Timestamps"
    sql: max(${dbt_valid_from_raw}) ;;
  }

  measure: min_updated_raw {
    type: date_time
    description: "Maximum updated timestamp"
    group_label: "Snapshot Timestamps"
    sql: min(${dbt_updated_raw}) ;;
  }

  measure: max_updated_raw {
    type: date_time
    description: "Minimum updated timestamp"
    group_label: "Snapshot Timestamps"
    sql: max(${dbt_updated_raw}) ;;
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
        reconciliation_id,
        ns_journal_entry_id,
        ns_account_number,
        source,
        match_case_description,
        ns_account_name,
        ns_account_description,
        fintech_invoice_payment_status,
        client_payment_invoice_type,
        payin_rev_stream,
        payin_rev_amount_lc,
        ns_lc_amount,
        diff_lc,
        payin_rev_amount_usd,
        ns_usd_amount,
        diff_usd,
        fintech_revenue_usd,
        reconciliation_exists_in_tms,
        is_amount_consistent_usd,
        is_amount_close_match_usd,
        is_amount_consistent_lc,
        is_amount_close_match_lc,
        invoice_paid_date,
        ns_transaction_date,
        tms_transaction_created_date,
        invoice_status,
        reconciliation_id_array,
        invoice_id_array,
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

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

  measure: sum_payin_rev_amount_lc {
    type: sum
    value_format_name: decimal_0
    sql: ${payin_rev_amount_lc} ;;
    description: "Local currency amount for the pay-in revenue stream"
    drill_fields: [detail*]
  }

  measure: sum_ns_lc_amount {
    type: sum
    value_format_name: decimal_0
    sql: ${ns_lc_amount} ;;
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

  measure: sum_payin_rev_amount_usd {
    type: sum
    value_format_name: decimal_0
    sql: ${payin_rev_amount_usd} ;;
    description: "USD amount for the pay-in revenue stream"
    drill_fields: [detail*]
  }

  measure: sum_ns_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: ${ns_usd_amount} ;;
    description: "USD amount recorded in Netsuite"
    drill_fields: [detail*]
  }

  measure: sum_diff_usd {
    type: sum
    value_format_name: decimal_0
    sql: ${diff_usd} ;;
    description: "Difference in USD between pay-in revenue and Netsuite records"
    drill_fields: [detail*]
  }

  measure: sum_abs_diff_usd {
    type: sum
    value_format_name: decimal_0
    sql: abs(${diff_usd}) ;;
    description: "Difference in USD between pay-in revenue and Netsuite records"
    drill_fields: [detail*]
  }

  measure: sum_fintech_revenue_usd {
    type: sum
    value_format_name: decimal_0
    sql: ${fintech_revenue_usd} ;;
    description: "Total fintech revenue in USD"
    drill_fields: [detail*]
  }

#}

}
