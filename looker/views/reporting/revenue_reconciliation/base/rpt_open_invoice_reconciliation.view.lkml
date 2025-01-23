view: rpt_open_invoice_reconciliation {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_revenue_reconciliation.rpt_open_invoice_reconciliation
   -- if prod -- analytics.rpt_revenue_reconciliation.rpt_open_invoice_reconciliation
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:11/08/24;;
## Updated date:11/08/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: platform_invoice_id {
    type: string
    sql: ${TABLE}.platform_invoice_id ;;
    description: "Invoice id from fact_invoices"
  }

  dimension: ns_invoice_id {
    type: string
    sql: ${TABLE}.ns_invoice_id ;;
    description: "Invoice id from netsuite"
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}.contract_id ;;
    description: "Contract id from platform"
  }

  dimension: parent_invoice_id {
    type: string
    sql: ${TABLE}.parent_invoice_id ;;
    description: "Parent invoice id"
  }

  dimension: adjusted_parent_invoice_id {
    type: string
    sql: ${TABLE}.adjusted_parent_invoice_id ;;
    description: "Adjusted parent invoice id"
  }

  dimension: deel_organization_type {
    type: string
    sql: ${TABLE}.deel_organization_type ;;
    description: "Organization type from the invoice"
  }

  dimension: invoice_status {
    type: string
    sql: ${TABLE}.invoice_status ;;
    description: "Invoice status from the child invoice"
  }

  dimension: parent_invoice_status {
    type: string
    sql: ${TABLE}.parent_invoice_status ;;
    description: "Invoice status from the parent invoice"
  }

  dimension: reconciliation_direction {
    type: string
    sql: ${TABLE}.reconciliation_direction ;;
    description: "Direction of the reconciliation ns_to_platform or platform_to_ns."
  }


  dimension: ns_journal_type {
    type: string
    sql: ${TABLE}.ns_journal_type ;;
    description: "Journal type for this invoice in NetSuite."
  }

  dimension: ns_journal_entry {
    type: string
    sql: ${TABLE}.ns_journal_entry ;;
    description: "Unique id of the journal entry in netsuite"
  }

  dimension: platform_invoice_amount_lc {
    type: number
    sql: ${TABLE}.platform_invoice_amount_lc ;;
    description: "Invoice value in local currency coming from fact_invoices"
  }

  dimension: platform_invoice_amount_usd {
    type: number
    sql: ${TABLE}.platform_invoice_amount_usd ;;
    description: "Invoice value in usd coming from fact_invoices"
  }

  dimension: ns_invoice_amount_lc {
    type: number
    sql: ${TABLE}.ns_invoice_amount_lc ;;
    description: "Invoice value in local currency coming from netsuite"
  }

  dimension: ns_invoice_amount_usd {
    type: number
    sql: ${TABLE}.ns_invoice_amount_usd ;;
    description: "Invoice value in usd coming from netsuite"
  }

  dimension: platform_invoice_abs_amount_lc {
    type: number
    sql: ${TABLE}.platform_invoice_abs_amount_lc ;;
    description: "Absolute invoice value in local currency coming from fact_invoices"
  }

  dimension: platform_invoice_abs_amount_usd {
    type: number
    sql: ${TABLE}.platform_invoice_abs_amount_usd ;;
    description: "Asbolute invoice value in usd coming from fact_invoices"
  }

  dimension: ns_invoice_abs_amount_lc {
    type: number
    sql: ${TABLE}.ns_invoice_abs_amount_lc ;;
    description: "Absolute invoice value in local currency coming from netsuite"
  }

  dimension: ns_invoice_abs_amount_usd {
    type: number
    sql: ${TABLE}.ns_invoice_abs_amount_usd ;;
    description: "Absolute invoice value in usd coming from netsuite"
  }

  dimension: platform_netsuite_diff_lc {
    type: number
    sql: ${TABLE}.platform_netsuite_diff_lc ;;
    description: "Difference between platform and netsuite invoice value in local currency"
  }

  dimension: platform_netsuite_diff_usd {
    type: number
    sql: ${TABLE}.platform_netsuite_diff_usd ;;
    description: "Difference between platform and netsuite invoice value in USD"
  }

  dimension: platform_netsuite_abs_diff_lc {
    type: number
    sql: ${TABLE}.platform_netsuite_abs_diff_lc ;;
    description: "Absolute difference between platform and netsuite invoice value in local currency"
  }

  dimension: platform_netsuite_abs_diff_usd {
    type: number
    sql: ${TABLE}.platform_netsuite_abs_diff_usd ;;
    description: "Absolute difference between platform and netsuite invoice value in USD"
  }

  dimension: match_case_description {
    type: string
    sql: ${TABLE}.match_case_description ;;
    description: "Describes the matching case between deposit data and NetSuite data based on date and amount comparisons"
  }

  dimension: ns_je_link {
    type: string
    sql: ${TABLE}.ns_je_link ;;
    description: "Link to the journal entry on netsuite"
  }

  dimension: admin_dash_link {
    type: string
    sql: ${TABLE}.admin_dash_link ;;
    description: "Link to the invoice on admin"
  }

  dimension: ns_transaction_date {
    type: date
    sql: ${TABLE}.ns_transaction_date ;;
    description: "Transaction date in netsuite"
  }

  dimension_group: platform_parent_invoice_transaction_created {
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
    sql: ${TABLE}.platform_parent_invoice_transaction_created_at ;;
    description: "Transaction timestamp of the parent invoice"
  }

  dimension_group: platform_invoice_paid {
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
    sql: ${TABLE}.platform_invoice_paid_at ;;
    description: "Paid timestamp of the invoice from fact_invoices"
  }

  dimension_group: platform_invoice_issued {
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
    sql: ${TABLE}.platform_invoice_issued_at ;;
    description: "Issued date of the invoice from fact_invoices"
  }

  dimension: is_invoice_open_eoy_2023 {
    type: yesno
    sql: ${TABLE}.is_invoice_open_eoy_2023 ;;
    description: "Boolean indicating if an invoice was open (issued but not paid) on the EOY 2023"
  }

  dimension: is_invoice_paid_date_match {
    type: yesno
    sql: ${TABLE}.is_invoice_paid_date_match ;;
    description: "Boolean indicating if the paid date from fact_invoice is matching the netsuite transacted date"
  }


  dimension: is_invoice_issued_date_match {
    type: yesno
    sql: ${TABLE}.is_invoice_issued_date_match ;;
    description: "Boolean indicating if the issued date from fact_invoice is matching the netsuite transacted date"
  }


  dimension: is_ns_invoice_missing {
    type: yesno
    sql: ${TABLE}.is_ns_invoice_missing ;;
    description: "Boolean indicating if the invoice is in fact_invoice but missing in ns"
  }


  dimension: is_lc_amount_approximate_match {
    type: yesno
    sql: ${TABLE}.is_lc_amount_approximate_match ;;
    description: "Boolean indicating if invoice amount is matching for lc (absolute difference less than 1 LC)"
  }

  dimension: is_usd_amount_approximate_match {
    type: yesno
    sql: ${TABLE}.is_lc_amount_approximate_match ;;
    description: "Boolean indicating if invoice amount is matching for usd currency (absolute difference less than 5 USD)"
  }
#}

}
