include: "../base/reconciliation_contractor_clearing.view.lkml"
view: +reconciliation_contractor_clearing {


##################
#---VIEW ADMIN---#
##################

## Owner:'ANTONIN_JANMOT' ;;
## Created date:02/18/25;;
## Updated date:02/18/25;;


##################
#---PARAMETERS---#
##################

#{

  parameter: min_date_parameter {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the minimum date to include."
  }

  parameter: max_date_parameter {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the maximum date to include."
  }

  parameter: balance_as_of_date {
    type: date
    group_label: "Date Filter Parameters"
    description: "Use this field to select the max date to balance sheet"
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

#}

############
#---SETS---#
############

#{

set: detail {
    fields: [
        platform_invoice_id,
        ns_invoice_id,
        platform_amount_usd,
        ns_amount_usd,
        ns_in_range_amount_usd,
        platform_in_range_amount_usd,
        ns_journal_entry_id,
        ns_transaction_id,
        ns_external_id_prefix,
        ns_external_id_suffix,
        platform_date,
        ns_transaction_date,
        ns_posting_date
    ]
}


#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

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

  dimension: is_transaction_date_within_parameters {
    type: yesno
    sql: (${ns_posting_date} is not null and
          coalesce({% parameter min_date_parameter %} <= ${platform_raw}, true) and
          coalesce({% parameter max_date_parameter %} > ${platform_raw}, true)) ;;
    hidden: yes
    description: "Is the transaction Date within the Min/Max Date Parameters."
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

  dimension: is_date_within_parameters {
    type: yesno
    group_label: "Date Filter Field"
    sql: (${platform_raw} is not null and
            coalesce({% parameter min_date_parameter %} <= ${platform_raw}, true)
            and coalesce({% parameter max_date_parameter %} > ${platform_raw}, true)) ;;
    description: "Is the invoice between min and max parameters"
  }

  dimension: is_ns_date_within_parameters {
    type: yesno
    group_label: "Date Filter Field"
    sql: (${ns_posting_date} is not null and
          coalesce({% parameter min_date_parameter %} <= ${ns_posting_date}, true) and
          coalesce({% parameter max_date_parameter %} > ${ns_posting_date}, true)) ;;
    description: "Is the NS Date within the Min/Max Date Parameters."
  }

  dimension: date_filter {
    type: yesno
    group_label: "Date Filter Field"
    sql:
      iff(coalesce(${is_date_within_parameters}, false) or coalesce(${is_ns_date_within_parameters}, false), true, false) ;;
    description: "If either platform date or ns date are within the Min/Max Date Parameters."
  }

  dimension: is_balance_as_of_date {
    type: yesno
    group_label: "Date Filter Field"
    label: "Balance as of Date (< max date)"
    sql:
      ${ns_posting_date} < {% parameter balance_as_of_date %} ;;
    description: "If either transaction date or NS Date are within the Min/Max Date Parameters."
  }

  dimension: ns_in_range_amount_usd {
    type: number
    group_label: "In Range Comparison"
    sql: iff(${is_ns_date_within_parameters} = true, ${ns_amount_usd}, null) ;;
    value_format_name: decimal_0
    description: "USD amount from NS within date range"
    drill_fields: [detail*]
  }

  dimension: platform_in_range_amount_usd {
    type: number
    group_label: "In Range Comparison"
    sql: iff(${is_date_within_parameters} = true, ${platform_amount_usd}, null) ;;
    value_format_name: decimal_0
    description: "USD amount from platform within date range"
    drill_fields: [detail*]
  }

  dimension: diff_in_range_usd  {
    type: number
    group_label: "In Range Comparison"
    sql: round(${platform_in_range_amount_usd} - coalesce(${ns_in_range_amount_usd}, 0), 2) ;;
    value_format_name: decimal_0
    description: "Difference between platform and netsuite in date range."
    drill_fields: [detail*]
  }

  dimension: abs_diff_in_range_usd  {
    type: number
    group_label: "In Range Comparison"
    sql: abs(${diff_in_range_usd}) ;;
    value_format_name: decimal_0
    description: "Abs difference between platform and netsuite in date range."
    drill_fields: [detail*]
  }

  dimension: is_amount_consistent_in_range {
    type: yesno
    group_label: "In Range Comparison"
    sql: coalesce(abs(diff_usd) <= 15, false) ;;
    description: "Indicated if the invoices considered in range have matching amounts."
    drill_fields: [detail*]
  }

  dimension: match_case_description_in_range  {
    type: string
    group_label: "In Range Comparison"
    sql:
      case
        when
          ${is_ns_date_within_parameters} = false
          and ${match_case_description} not in ('01.00: Platform only', '01.01: Platform only | is_paired_tms_transaction = false')
            then ${match_case_description} || ' | NS outside of date range'
        else ${match_case_description}
      end ;;
    description: "Indicated if the invoices considered in range have matching amounts."
    drill_fields: [detail*]
  }

  dimension: date_filter {
    type: yesno
    group_label: "Date Filter Field"
    sql:
      ${is_transaction_date_within_parameters} or ${is_ns_date_within_parameters} ;;
    description: "If either transaction date or NS Date are within the Min/Max Date Parameters."
  }

  dimension: date_category {
    type: string
    group_label: "Date Filter Field"
    sql:
      case
        when ${is_ns_date_within_parameters} = true and ${is_transaction_date_within_parameters} = true then 'ns_within_date_range'
        when ${is_ns_date_within_parameters} = true and ${is_transaction_date_within_parameters} = false then 'ns_within_date_range'
        when ${is_ns_date_within_parameters} = false and ${is_transaction_date_within_parameters} = true then 'only_platform_within_date_range'
        when ${is_ns_date_within_parameters} = false and ${is_transaction_date_within_parameters} = false then 'outside_date_range'
      end
      ;;
    description: "If platform date is and NS Date are within the Min/Max Date Parameters."
  }

  dimension: date_subcategory {
    type: string
    group_label: "Date Filter Field"
    sql:
      case
        when ${is_ns_date_within_parameters} = true and ${is_transaction_date_within_parameters} = true then 'both_dates_within_range'
        when ${is_ns_date_within_parameters} = true and ${is_transaction_date_within_parameters} = false then 'only_ns_within_date_range'
        when ${is_ns_date_within_parameters} = false and ${is_transaction_date_within_parameters} = true then 'only_platform_within_date_range'
        when ${is_ns_date_within_parameters} = false and ${is_transaction_date_within_parameters} = false then 'outside_date_range'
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
    sql: ${unique_key} ;;
    value_format_name: decimal_0
    group_label: " Count"
    description: "Count of events"
    drill_fields: [detail*]
  }

  measure: total_amount_usd {
    type: sum
    sql: ${platform_amount_usd} ;;
    value_format_name: decimal_0
    description: "Total USD amount"
    drill_fields: [detail*]
  }

  measure: total_ns_amount_usd {
    type: sum
    sql: ${ns_amount_usd} ;;
    value_format_name: decimal_0
    description: "Total USD amount from NS"
    drill_fields: [detail*]
  }

  measure: total_ns_in_range_amount_usd {
    type: sum
    sql: ${ns_in_range_amount_usd} ;;
    value_format_name: decimal_0
    description: "Total USD amount from NS within date range"
    drill_fields: [detail*]
  }

  measure: total_platform_in_range_amount_usd {
    type: sum
    sql: ${platform_in_range_amount_usd} ;;
    value_format_name: decimal_0
    description: "Total USD amount from platform within date range"
    drill_fields: [detail*]
  }

  measure: total_diff_usd {
    type: sum
    group_label: " Diff"
    sql: ${diff_usd} ;;
    value_format_name: usd_0
    description: "Total difference between usd_amount and ns_usd_amount"
    drill_fields: [detail*]
  }

  measure: total_abs_diff_usd {
    type: sum
    group_label: " Diff"
    sql: abs(${diff_usd}) ;;
    value_format_name: usd_0
    description: "Total absolute difference between usd_amount and ns_usd_amount"
    drill_fields: [detail*]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
