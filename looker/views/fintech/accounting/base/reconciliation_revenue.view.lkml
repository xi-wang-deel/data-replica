view: reconciliation_revenue {
  sql_table_name:
   -- if dev -- dev_analytics.accounting.reconciliation_revenue
   -- if prod -- analytics.accounting.reconciliation_revenue
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Thomas Chan ;;
## Created date: 2024-09-12 ;;
## Updated date: 2024-09-12 ;;
## Description: Compares Fact Revenues with NetSuite.;;

#}


##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      ns_account_number,
      revenue_stream_name,
      source,
      invoice_id,
      fact_invoices.status,
      fact_invoices.issued_date,
      fact_invoices.paid_date,
      fact_invoices.amount,
      fact_invoices.amount_usd,
      fact_invoices.fx_rate,
      fact_invoices.currency,
      match_case_description,
      fr_revenue_date,
      ns_revenue_date,
      fr_lc_amount,
      ns_lc_amount,
      dim_diff_ns_to_fr_lc,
      fr_usd_amount,
      ns_usd_amount,
      dim_diff_ns_to_fr_usd,
      fr_fx_rate,
      ns_fx_rate,
      fr_currency,
      ns_currency,
      list_ns_journal_entry_ids,
      list_revenue_keys,
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: ns_account_number {
    type: number
    sql: ${TABLE}.ns_account_number ;;
    label: "NS Account Number"
    description: "NetSuite account number."
  }

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Either the entry is found in 'both' sources, or only 'fact_revenues' or 'netsuite'."
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}.invoice_id ;;
    description: ""
    link: {
      label: "View FR Revenue Entries"
      url: "https://deel.cloud.looker.com/looks/8451?f[revenues.invoice_id]={{ value }}"
    }
    link: {
      label: "View NS Revenue Entries"
      url: "https://deel.cloud.looker.com/looks/8452?f[netsuite_transaction_lines.invoice_id]={{ value }}"
    }
    link: {
      label: "View Invoice in Admin"
      url: "https://admin.deel.network/invoices/single/{{ value | round }}"
    }
  }

  dimension: list_revenue_keys {
    type: string
    sql: ${TABLE}.list_revenue_keys ;;
    description: "List of all revenue_key's from the fact_revenues."
    link: {
      label: "View FR Revenue Entries"
      url: "https://deel.cloud.looker.com/looks/8451?f[revenues.primary_key]={{ value }}"
    }
  }

  dimension: list_ns_transaction_ids {
    type: string
    sql: ${TABLE}.list_ns_transaction_ids ;;
    label: "List NS Transaction IDs"
    description: "List of Transaction ID's from NetSuite."
    link: {
      label: "View NS Revenue Entries"
      url: "https://deel.cloud.looker.com/looks/8452?f[netsuite_transaction_lines.transaction_id]={{ value }}"
    }
  }

  dimension: list_ns_transaction_line_unique_keys {
    type: string
    sql: ${TABLE}.list_ns_transaction_line_unique_keys ;;
    label: "List NS Transaction Line Unique Keys"
    description: "List of Unique Key's from NetSuite."
    link: {
      label: "View NS Revenue Entries"
      url: "https://deel.cloud.looker.com/looks/8452?f[netsuite_transaction_lines.unique_key]={{ value }}"
    }
  }

  dimension: list_ns_journal_entry_ids {
    type: string
    sql: ${TABLE}.list_ns_journal_entry_ids ;;
    label: "List NS Journal Entry IDs"
    description: "List of Journal Entry IDs from NetSuite."
    link: {
      label: "View NS Revenue Entries"
      url: "https://deel.cloud.looker.com/looks/8452?f[netsuite_transaction_lines.journal_entry_id]={{ value }}"
    }
  }

  dimension_group: fr_revenue {
    type: time
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.fr_revenue_date ;;
    label: "FR Revenue"
    description: "fact_revenues' revenue_date. Where there is a grouping, this takes the minimum date."
  }

  dimension: fr_lc_amount {
    type: number
    sql: ${TABLE}.fr_lc_amount ;;
    hidden: yes
    label: "FR LC Amount"
    value_format_name: usd
    description: ""
  }

  dimension: fr_usd_amount {
    type: number
    sql: ${TABLE}.fr_usd_amount ;;
    hidden: yes
    label: "FR USD Amount"
    value_format_name: usd
    description: ""
  }

  dimension: fr_currency {
    type: string
    sql: ${TABLE}.fr_currency ;;
    label: "FR Currency"
    description: "FR's Local Currency. If there are multiple currencies, this field lists the unique ones."
  }

  dimension: fr_fx_rate {
    type: string
    sql: ${TABLE}.fr_fx_rate ;;
    label: "FR FX Rate"
    description: "FR's FX Rate where USD is the base. E.g. USD Amount * fx_rate = LC Amount. If there are multiple FX rates, this field lists the unique ones."
  }

  dimension_group: ns_revenue {
    type: time
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.ns_revenue_date ;;
    label: "NS Revenue"
    description: "Equal to NetSuite transaction date. Where there is a grouping, this takes the minimum date."
  }

  dimension: ns_lc_amount {
    type: number
    sql: ${TABLE}.ns_lc_amount ;;
    hidden: yes
    label: "NS LC Amount"
    value_format_name: usd
    description: ""
  }

  dimension: ns_usd_amount {
    type: number
    sql: ${TABLE}.ns_usd_amount ;;
    hidden: yes
    label: "NS USD Amount"
    value_format_name: usd
    description: ""
  }

  dimension: ns_currency {
    type: string
    sql: ${TABLE}.ns_currency ;;
    label: "NS Currency"
    description: "NS's Local Currency. If there are multiple currencies, this field lists the unique ones."
  }

  dimension: ns_fx_rate {
    type: string
    sql: ${TABLE}.ns_fx_rate ;;
    label: "NS FX Rate"
    description: "NS's FX Rate where USD is the base. E.g. USD Amount * fx_rate = LC Amount. If there are multiple FX rates, this field lists the unique ones."
  }

  dimension: revenue_stream_name {
    type: string
    sql: ${TABLE}.revenue_stream_name ;;
    description: ""
  }

  dimension: primary_key {
    type: string
    sql: ${TABLE}.primary_key ;;
    primary_key: yes
    description: ""
  }

  dimension: usd_amount_estimate {
    type: number
    sql: ${TABLE}.usd_amount_estimate ;;
    hidden: yes
    label: "USD Amount Estimate"
    value_format_name: usd
    description: ""
  }

  dimension: is_revenue_date_match {
    type: yesno
    sql: ${TABLE}.is_revenue_date_match ;;
    group_label: "Match Booleans"
    description: "Yes if fact_revenue's revenue date is equal to NetSuite's."
  }


  dimension: is_revenue_year_month_match  {
    type: yesno
    sql: ${TABLE}.is_revenue_year_month_match ;;
    group_label: "Match Booleans"
    description: "Yes if fact_revenue's revenue year-month is equal to NetSuite's."
  }

  dimension: is_usd_amount_match {
    type: yesno
    sql: ${TABLE}.is_usd_amount_match ;;
    group_label: "Match Booleans"
    description: "If the Amounts in USD are a match, with no rounding."
  }

  dimension: is_lc_amount_match {
    type: yesno
    sql: ${TABLE}.is_lc_amount_match ;;
    group_label: "Match Booleans"
    label: "Is LC Amount Match"
    description: "If the Amounts in LC are a match, with no rounding."
  }

  dimension: is_usd_amount_approximate_match {
    type: yesno
    sql: ${TABLE}.is_usd_amount_approximate_match ;;
    group_label: "Match Booleans"
    description: "If the Amounts in USD are within $1."
  }

  dimension: is_lc_amount_approximate_match {
    type: yesno
    sql: ${TABLE}.is_lc_amount_approximate_match ;;
    group_label: "Match Booleans"
    label: "Is LC Amount Approximate Match"
    description: "If the Amounts in LC are within $1."
  }

  dimension: is_fx_rate_match {
    type: yesno
    sql: ${TABLE}.is_fx_rate_match ;;
    group_label: "Match Booleans"
    label: "Is FX Rate Match"
    description: "If the FX Rates are a match, up to 5 decimals."
  }

  dimension: match_case_description {
    type: string
    sql: ${TABLE}.match_case_description ;;
    order_by_field: match_case
    description: "String describing what the match outcome is."
  }

  dimension: match_case {
    type: number
    sql: ${TABLE}.match_case ;;
    description: "Match case number."
  }

  dimension: dim_diff_ns_to_fr_usd {
    type: number
    sql: coalesce(${ns_usd_amount}, 0) - coalesce(${fr_usd_amount}, 0) ;;
    hidden: yes
    label: "Diff NS to FR USD"
    value_format_name: usd
    description: "NS USD Amount subtracted by FR USD Amount."
  }

  dimension: dim_diff_ns_to_fr_lc {
    type: number
    sql: coalesce(${ns_lc_amount}, 0) - coalesce(${fr_lc_amount}, 0) ;;
    hidden: yes
    label: "Diff NS to FR LC"
    value_format_name: usd
    description: "NS USD Amount subtracted by FR USD Amount."
  }

#}

##################
#--- MEASURES ---#
##################

#{

  measure: sum_fr_lc_amount {
    type: sum
    sql: ${fr_lc_amount} ;;
    label: "FR LC Amount"
    value_format_name: usd_0
    description: "Sum of fact_revenue's Amount in Local Currency."
    drill_fields: [detail*]
  }

  measure: sum_fr_usd_amount {
    type: sum
    sql: ${fr_usd_amount} ;;
    label: "FR USD Amount"
    value_format_name: usd_0
    description: "Sum of fact_revenue's Amount in USD."
    drill_fields: [detail*]
  }

  measure: sum_ns_lc_amount {
    type: sum
    sql: ${ns_lc_amount} ;;
    label: "NS LC Amount"
    value_format_name: usd_0
    description: "Sum of NetSuite's Amount in Local Currency."
    drill_fields: [detail*]
  }

  measure: sum_ns_usd_amount {
    type: sum
    sql: ${ns_usd_amount} ;;
    label: "NS USD Amount"
    value_format_name: usd_0
    description: "Sum of NetSuite's Amount in USD."
    drill_fields: [detail*]
  }

  measure: sum_usd_amount_estimate {
    type: sum
    sql: ${usd_amount_estimate} ;;
    label: "USD Amount Estimate"
    value_format_name: usd_0
    description: "A singular field to estimate the USD Amount. It uses the fact_revenues USD Amount first,
    but if that is missing, then it uses the NetSuite USD Amount."
    drill_fields: [detail*]
  }

  measure: count {
    type: count
    value_format_name: decimal_0
    description: "Matched entries are only counted once per revenue stream. All unmatched entries are also counted."
    drill_fields: [detail*]
  }

  dimension_group: dbt_valid_from {
    type: time
    timeframes: [
      raw,
      time,
      date
    ]
    sql: ${TABLE}.dbt_valid_from ;;
    group_label: "Snapshot Timestamps"
    description: "First date from which this record is valid from in the snapshots"
 }

  dimension_group: dbt_valid_to {
    type: time
    timeframes: [
      raw,
      time,
      date
    ]
    sql: ${TABLE}.dbt_valid_to ;;
    group_label: "Snapshot Timestamps"
    description: "First date from which this record is valid until in the snapshots. If null, still valid"
  }

  dimension_group: dbt_updated {
    type: time
    timeframes: [
      raw,
      time,
      date
    ]
    sql: ${TABLE}.dbt_updated_at ;;
    group_label: "Snapshot Timestamps"
    description: "Time at which the record was updated in the snapshots"
  }

  dimension: report_type {
    type: string
    sql: ${TABLE}.report_type ;;
    group_label: "Snapshot"
    description: "Indicates if the data is coming from snapshot or live."
  }

#}

}
