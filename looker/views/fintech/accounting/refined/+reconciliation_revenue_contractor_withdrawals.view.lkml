include: "../base/reconciliation_revenue_contractor_withdrawals.view.lkml"
view: +reconciliation_revenue_contractor_withdrawals {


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
        unique_key,
        reconciliation_id,
        withdrawal_id,
        journal_entry_id,
        deel_platform_type,
        source,
        match_case_description,
        fintech_revenue_lc,
        fintech_revenue_usd,
        ns_amount_lc,
        ns_amount_usd,
        diff_lc,
        diff_usd,
        fintech_revenue_reconciliation_usd,
        is_amount_consistent,
        is_date_match,
        ns_transaction_at_date,
        tms_transaction_created_at_date,
        withdrawal_created_at_date
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: is_date_within_parameters {
    type: yesno
    sql: (${tms_transaction_created_at_date} is not null and
          coalesce({% parameter min_date_parameter %} <= ${tms_transaction_created_at_date}, true) and
          coalesce({% parameter max_date_parameter %} > ${tms_transaction_created_at_date}, true)) ;;
    hidden: yes
    description: "Is the deposit Date within the Min/Max Date Parameters."
  }

  dimension: is_ns_date_within_parameters {
    type: yesno
    sql: (${ns_transaction_at_date} is not null and
          coalesce({% parameter min_date_parameter %} <= ${ns_transaction_at_date}, true) and
          coalesce({% parameter max_date_parameter %} > ${ns_transaction_at_date}, true)) ;;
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
#}

#################
#--- MEASURES ---#
#################

#{
  measure: total_amount_lc {
    type: sum
    sql: ${fintech_revenue_lc} ;;
    value_format_name: decimal_0
    description: "Total local currency amount"
    drill_fields: [detail*]
  }

  measure: total_amount_usd {
    type: sum
    sql: ${fintech_revenue_usd} ;;
    value_format_name: decimal_0
    description: "Total local currency amount"
    drill_fields: [detail*]
  }

  measure: total_ns_amount_lc {
    type: sum
    sql: ${ns_amount_lc} ;;
    value_format_name: decimal_0
    description: "Total local currency amount from NS"
    drill_fields: [detail*]
  }

  measure: total_ns_amount_usd {
    type: sum
    sql: ${ns_amount_usd} ;;
    value_format_name: decimal_0
    description: "Total USD amount from NS"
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

  # revenue breakdown

  measure: total_payout_variable_usd {
    type: sum
    group_label: "Revenue"
    sql: ${payout_variable_usd} ;;
    value_format_name: decimal_0
    description: "Total USD amount for variable payout"
    drill_fields: [detail*]
  }

  measure: total_payout_fixed_usd {
    type: sum
    group_label: "Revenue"
    sql: ${payout_fixed_usd} ;;
    value_format_name: decimal_0
    description: "Total USD amount for fixed payout"
    drill_fields: [detail*]
  }

  measure: total_payout_fx_spread_usd {
    type: sum
    group_label: "Revenue"
    sql: ${payout_fx_spread_usd} ;;
    value_format_name: decimal_0
    description: "Total USD amount for FX spread payout"
    drill_fields: [detail*]
  }

  measure: total_payout_cross_border_usd {
    type: sum
    group_label: "Revenue"
    sql: ${payout_cross_border_usd} ;;
    value_format_name: decimal_0
    description: "Total USD amount for cross-border payout"
    drill_fields: [detail*]
  }

  measure: total_ns_payout_variable_usd {
    type: sum
    group_label: "Revenue"
    sql: ${ns_payout_variable_usd} ;;
    value_format_name: decimal_0
    description: "Total USD amount for NS variable payout"
    drill_fields: [detail*]
  }

  measure: total_ns_payout_fixed_usd {
    type: sum
    group_label: "Revenue"
    sql: ${ns_payout_fixed_usd} ;;
    value_format_name: decimal_0
    description: "Total USD amount for NS fixed payout"
    drill_fields: [detail*]
  }

  measure: total_ns_payout_fx_spread_usd {
    type: sum
    group_label: "Revenue"
    sql: ${ns_payout_fx_spread_usd} ;;
    value_format_name: decimal_0
    description: "Total USD amount for NS FX spread payout"
    drill_fields: [detail*]
  }

  measure: total_ns_payout_cross_border_usd {
    type: sum
    group_label: "Revenue"
    sql: ${ns_payout_cross_border_usd} ;;
    value_format_name: decimal_0
    description: "Total USD amount for NS cross-border payout"
    drill_fields: [detail*]
  }

  measure: total_diff_payout_variable_usd {
    type: sum
    group_label: "diff - Revenue"
    sql: ${diff_payout_variable_usd} ;;
    value_format_name: usd_0
    description: "Total difference in USD for variable payout"
    drill_fields: [detail*]
  }

  measure: total_diff_payout_fixed_usd {
    type: sum
    group_label: "diff - Revenue"
    sql: ${diff_payout_fixed_usd} ;;
    value_format_name: usd_0
    description: "Total difference in USD for fixed payout"
    drill_fields: [detail*]
  }

  measure: total_diff_payout_fx_spread_usd {
    type: sum
    group_label: "diff - Revenue"
    sql: ${diff_payout_fx_spread_usd} ;;
    value_format_name: usd_0
    description: "Total difference in USD for FX spread payout"
    drill_fields: [detail*]
  }

  measure: total_diff_payout_cross_border_usd {
    type: sum
    group_label: "diff - Revenue"
    sql: ${diff_payout_cross_border_usd} ;;
    value_format_name: usd_0
    description: "Total difference in USD for cross-border payout"
    drill_fields: [detail*]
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

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
