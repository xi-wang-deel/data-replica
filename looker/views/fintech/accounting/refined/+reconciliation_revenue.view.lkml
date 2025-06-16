include: "../base/reconciliation_revenue.view.lkml"

view: +reconciliation_revenue {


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

###########################
#--- CUSTOM DIMENSIONS ---#
###########################

#{

  dimension: is_fr_revenue_date_within_parameters {
    type: yesno
    sql: (${fr_revenue_date} is not null and
          coalesce({% parameter min_date_parameter %} <= ${fr_revenue_date}, true) and
          coalesce({% parameter max_date_parameter %} >= ${fr_revenue_date}, true)) ;;
    hidden: yes
    description: "Is the FR Revenue Date within the Min/Max Date Parameters."
  }

  dimension: is_ns_revenue_date_within_parameters {
    type: yesno
    sql: (${ns_revenue_date} is not null and
          coalesce({% parameter min_date_parameter %} <= ${ns_revenue_date}, true) and
          coalesce({% parameter max_date_parameter %} >= ${ns_revenue_date}, true)) ;;
    hidden: yes
    description: "Is the NS Revenue Date within the Min/Max Date Parameters."
  }

  dimension: date_filter {
    type: yesno
    group_label: "Date Filter Field"
    sql:
      ${is_fr_revenue_date_within_parameters} or ${is_ns_revenue_date_within_parameters} ;;
    description: "If either FR Revenue Date or NS Revenue Date are within the Min/Max Date Parameters."
  }

  dimension: is_fr_revenue_date_and_invoice_issued_date_match {
    type: yesno
    sql: ${fr_revenue_date} = ${fact_invoices.issued_date} ;;
    group_label: "Match Booleans"
    label: "Is FR Date and Invoice Issued Date Match"
    description: ""
  }

  dimension: is_fr_revenue_date_and_invoice_paid_date_match {
    type: yesno
    sql: ${fr_revenue_date} = ${fact_invoices.paid_date} ;;
    group_label: "Match Booleans"
    label: "Is FR Date and Invoice Paid Date Match"
    description: ""
  }

  dimension: is_ns_revenue_date_and_invoice_issued_date_match {
    type: yesno
    sql: ${ns_revenue_date} = ${fact_invoices.issued_date} ;;
    group_label: "Match Booleans"
    label: "Is NS Date and Invoice Issued Date Match"
    description: ""
  }

  dimension: is_ns_revenue_date_and_invoice_paid_date_match {
    type: yesno
    sql: ${ns_revenue_date} = ${fact_invoices.paid_date} ;;
    group_label: "Match Booleans"
    label: "Is NS Date and Invoice Paid Date Match"
    description: ""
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

#}

#########################
#--- CUSTOM MEASURES ---#
#########################

#{

  measure: diff_ns_to_fr_usd {
    type: number
    value_format_name: usd_0
    label: "Diff NS to FR USD"
    sql: ${sum_ns_usd_amount} - ${sum_fr_usd_amount} ;;
    description: "NS USD Amount subtracted by FR USD Amount."
    drill_fields: [detail*]
  }

  measure: diff_ns_to_fr_usd_within_parameters {
    type: number
    value_format_name: usd_0
    group_label: "Within Parameters"
    label: "Diff NS to FR USD Within Parameters"
    sql: ${sum_ns_usd_amount_within_parameters} - ${sum_fr_usd_amount_within_parameters} ;;
    description: "NS USD Amount subtracted by FR USD Amount (Within Parameters)."
    drill_fields: [detail*]
  }

  measure: pct_ns_to_fr_usd {
    type: number
    value_format_name: percent_1
    label: "Pct NS vs FR USD"
    sql: div0(${sum_ns_usd_amount}, ${sum_fr_usd_amount}) ;;
    description: "NS USD Amount divided by FR USD Amount. Ideally it is 100% (when NS and FR are an exact match). This defaults to 0% if Revenue FR is $0."
    drill_fields: [detail*]
  }

  measure: pct_ns_to_fr_usd_within_parameters {
    type: number
    value_format_name: percent_1
    group_label: "Within Parameters"
    label: "Pct NS vs FR USD Within Parameters"
    sql: div0(${sum_ns_usd_amount_within_parameters}, ${sum_fr_usd_amount_within_parameters}) ;;
    description: "NS USD Amount divided by FR USD Amount (Within Parameters). Ideally it is 100% (when NS and FR are an exact match). This defaults to 0% if Revenue FR is $0."
    drill_fields: [detail*]
  }

  measure: sum_fr_lc_amount_within_parameters {
    type: sum
    sql: ${fr_lc_amount} ;;
    filters: [is_fr_revenue_date_within_parameters: "yes"]
    group_label: "Within Parameters"
    label: "FR LC Amount Within Parameters"
    value_format_name: usd_0
    description: "Sum of fact_revenue's Amount in Local Currency if FR Revenue Date is within the Min/Max Date Parameters."
    drill_fields: [detail*]
  }

  measure: sum_fr_usd_amount_within_parameters {
    type: sum
    sql: ${fr_usd_amount} ;;
    filters: [is_fr_revenue_date_within_parameters: "yes"]
    group_label: "Within Parameters"
    label: "FR USD Amount Within Parameters"
    value_format_name: usd_0
    description: "Sum of fact_revenue's Amount in USD if FR Revenue Date is within the Min/Max Date Parameters."
    drill_fields: [detail*]
  }

  measure: sum_ns_lc_amount_within_parameters {
    type: sum
    sql: ${ns_lc_amount} ;;
    filters: [is_ns_revenue_date_within_parameters: "yes"]
    group_label: "Within Parameters"
    label: "NS LC Amount Within Parameters"
    value_format_name: usd_0
    description: "Sum of NetSuite's Amount in Local Currency if NS Revenue Date is within the Min/Max Date Parameters."
    drill_fields: [detail*]
  }

  measure: sum_ns_usd_amount_within_parameters {
    type: sum
    sql: ${ns_usd_amount} ;;
    filters: [is_ns_revenue_date_within_parameters: "yes"]
    group_label: "Within Parameters"
    label: "NS USD Amount Within Parameters"
    value_format_name: usd_0
    description: "Sum of NetSuite's Amount in USD if NS Revenue Date is within the Min/Max Date Parameters."
    drill_fields: [detail*]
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

}
