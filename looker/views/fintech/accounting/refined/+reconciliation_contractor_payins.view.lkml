include: "../base/reconciliation_contractor_payins.view.lkml"
view: +reconciliation_contractor_payins {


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
    description: "Use this field to select the maximum date to include."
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
        transaction_id,
        invoice_id,
        tms_reconciliation_id,
        return_financial_transaction_id,
        profile_id,
        source,
        match_case_description,
        is_contractor_blocked,
        ns_journal_entry_id,
        ns_profile_id,
        ns_transaction_id,
        ns_external_id,
        ns_list_transaction_id,
        transaction_currency,
        amount_lc,
        amount_usd,
        ns_amount_lc,
        ns_amount_usd,
        diff_lc,
        diff_usd,
        has_same_profile_id,
        is_amount_consistent,
        is_date_match,
        is_tms_reconciled,
        paid_date,
        invoice_paid_date,
        ns_transaction_date,
        tms_transaction_date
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
    sql: ((${source} in ('payin_funding_transaction')
            and ${tms_transaction_date} is not null
            and coalesce({% parameter min_date_parameter %} <= ${tms_transaction_date}, true)
            and coalesce({% parameter max_date_parameter %} > ${tms_transaction_date}, true))
          or
          (${source} in ('payin_funding_transaction')
            and ${tms_transaction_date} is null
            and coalesce({% parameter min_date_parameter %} <= ${paid_date}, true)
            and coalesce({% parameter max_date_parameter %} > ${paid_date}, true))
          or
           (${source} in ('payin_deel_advance',
                            'pay_in_commission_microverse',
                            'payin_null_subtype',
                            'payin_invoice',
                            'payin_invoice_reconciled_by_transaction',
                            'pay_in_refund_to_contractor',
                            'lc_pair_advance_in',
                            'payin_transaction_not_implemented')
            and ${paid_date} is not null
            and coalesce({% parameter min_date_parameter %} <= ${paid_date}, true)
            and coalesce({% parameter max_date_parameter %} > ${paid_date}, true))) ;;
    description: "Is the invoice payment/payment date Date within the Min/Max Date Parameters."
  }

  dimension: is_ns_date_within_parameters {
    type: yesno
    sql: (${ns_transaction_date} is not null and
          coalesce({% parameter min_date_parameter %} <= ${ns_transaction_date}, true) and
          coalesce({% parameter max_date_parameter %} > ${ns_transaction_date}, true)) ;;
    description: "Is the NS Date within the Min/Max Date Parameters."
  }

  dimension: date_filter {
    type: yesno
    group_label: "Date Filter Field"
    sql:
      iff(coalesce(${is_date_within_parameters}, false) or coalesce(${is_ns_date_within_parameters}, false), true, false) ;;
    description: "If either payment date or NS Date are within the Min/Max Date Parameters."
  }

  dimension_group: platform {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: case
          when ${source} in ('payin_invoice', 'payin_invoice_reconciled_by_transaction') then ${invoice_paid_raw}
          when ${source} in ('payin_funding_transaction') then
               case
                    when ${tms_transaction_raw} is not null then ${tms_transaction_raw}
                    else ${paid_raw}
               end
          when ${source} in ('payin_deel_advance',
                                'pay_in_commission_microverse',
                                'payin_null_subtype',
                                'payin_invoice',
                                'payin_invoice_reconciled_by_transaction',
                                'pay_in_refund_to_contractor',
                                'payin_transaction_not_implemented')
            then ${paid_raw}
          else null
         end ;;
    description: "Platform dynamic date"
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

  measure: count_amount_consistent {
    type: count_distinct
    sql:  ${unique_key} ;;
    filters: [is_amount_consistent: "yes"]
    value_format_name: decimal_0
    group_label: " Count"
    description: "Count of events, when is_amount_consistent: true"
    drill_fields: [detail*]
  }

  measure: p_amount_consistent {
    type: number
    label: "% of amount consistent transactions"
    sql: ${count_amount_consistent} / ${count} ;;
    value_format_name: percent_1
    group_label: " Count"
    description: "percent of events, when is_amount_consistent: true"
    drill_fields: [detail*]
  }

  measure: total_amount_lc {
    type: sum
    sql: ${amount_lc} ;;
    value_format_name: decimal_0
    description: "Total local currency amount"
    drill_fields: [detail*]
  }

  measure: total_amount_usd {
    type: sum
    sql: ${amount_usd} ;;
    value_format_name: decimal_0
    description: "Total USD amount"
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
