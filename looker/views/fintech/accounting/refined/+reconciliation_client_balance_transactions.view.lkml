include: "../base/reconciliation_client_balance_transactions.view.lkml"
view: +reconciliation_client_balance_transactions {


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

  parameter: balance_as_of_date {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the max date to balance sheet"
  }
#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
        item_id,
        ns_invoice_id,
        ns_client_balance_transaction_id,
        ns_reconciliation_id,
        ns_journal_entry_id,
        ns_transaction_id,
        transaction_type,
        join_type,
        source,
        client_balance_type,
        ns_external_id_prefix,
        match_case_subtype,
        match_case_type,
        amount_usd,
        amount_lc,
        ns_amount_usd,
        ns_amount_lc,
        diff_lc,
        diff_usd,
        ns_transaction_date,
        ns_posting_date,
        created_date,
        available_date,
        client_balance_transaction_id_array,
        ns_journal_entry_id_array,
        ns_journal_entry_id_paired_array,
        ns_posting_date_array,
        ns_transaction_id_array,
        ns_created_by_email_array,
        ns_memo_array,
        organization_id_array,
        tms_receiver_id,
        tms_sender_id,
        tms_explanation,
        tms_financial_transaction_id_array
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: is_platform_date_within_parameters {
    type: yesno
    sql: (${available_date} is not null and
          coalesce({% parameter min_date_parameter %} <= ${available_date}, true) and
          coalesce({% parameter max_date_parameter %} > ${available_date}, true)) ;;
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
      ${is_platform_date_within_parameters} or ${is_ns_date_within_parameters} ;;
    description: "If either deposit date or NS Date are within the Min/Max Date Parameters."
  }

  dimension: is_balance_as_of_date {
    type: yesno
    group_label: "Date Filter Field"
    label: "Balance as of Date (< max date)"
    sql:
      ${ns_posting_date} < {% parameter balance_as_of_date %} ;;
    description: "If either deposit date or NS Date are within the Min/Max Date Parameters."
  }

  dimension: date_category {
    type: string
    group_label: "Date Filter Field"
    sql:
      case
        when ${is_ns_date_within_parameters} = true and ${is_platform_date_within_parameters} = true then 'ns_within_date_range'
        when ${is_ns_date_within_parameters} = true and ${is_platform_date_within_parameters} = false then 'ns_within_date_range'
        when ${is_ns_date_within_parameters} = false and ${is_platform_date_within_parameters} = true then 'only_platform_within_date_range'
        when ${is_ns_date_within_parameters} = false and ${is_platform_date_within_parameters} = false then 'outside_date_range'
      end
      ;;
    description: "If platform date is and NS Date are within the Min/Max Date Parameters."
  }

  dimension: date_subcategory {
    type: string
    group_label: "Date Filter Field"
    sql:
      case
        when ${is_ns_date_within_parameters} = true and ${is_platform_date_within_parameters} = true then 'both_dates_within_range'
        when ${is_ns_date_within_parameters} = true and ${is_platform_date_within_parameters} = false then 'only_ns_within_date_range'
        when ${is_ns_date_within_parameters} = false and ${is_platform_date_within_parameters} = true then 'only_platform_within_date_range'
        when ${is_ns_date_within_parameters} = false and ${is_platform_date_within_parameters} = false then 'outside_date_range'
      end
      ;;
    description: "If platform date is and NS Date are within the Min/Max Date Parameters."
  }
#}

#################
#--- MEASURES ---#
#################

#{

  measure: count {
    type: count_distinct
    sql: ${surrogate_key} ;;
    value_format_name: decimal_0
    group_label: " Count"
    description: "Count of events"
    drill_fields: [detail*]
  }

  measure: total_lc_amount {
    type: sum
    sql: ${amount_lc} ;;
    value_format_name: decimal_0
    description: "Total local currency amount from the deposit"
    drill_fields: [detail*]
  }

  measure: total_usd_amount {
    type: sum
    sql: ${amount_usd} ;;
    value_format_name: usd_0
    description: "Total USD amount of the deposit, calculated using NetSuite amounts when available"
    drill_fields: [detail*]
  }

  measure: total_ns_lc_amount {
    type: sum
    sql: ${ns_amount_lc} ;;
    value_format_name: decimal_0
    description: "Total local currency amount from NetSuite transaction lines"
    drill_fields: [detail*]
  }

  measure: total_ns_usd_amount {
    type: sum
    sql: ${ns_amount_usd} ;;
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

#########################
#--- Snapshot fields ---#
#########################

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


}
