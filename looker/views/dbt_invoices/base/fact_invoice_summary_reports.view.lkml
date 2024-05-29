view: fact_invoice_summary_reports {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_invoices.fact_invoice_summary_reports
   -- if prod -- analytics.dbt_invoices.fact_invoice_summary_reports
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date: 05/21/24
## Updated date: 05/21/24
## Description: Table for storing comparison between invoice summary report data from the platform and invoice platform data.

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      invoice_summary_report_id,
      organization_id,
      num_rows,
      num_results,
      num_invoices,
      created_raw
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: invoice_summary_report_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.invoice_summary_report_id ;;
    description: "Primary key"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Foreign key to organization id for which the summary report is generated"
  }

  dimension: team_ids {
    type: string
    sql: ${TABLE}.team_ids ;;
    description: "Array of foreign keys to team ids for which summary report is generated"
  }

  dimension: file_name {
    type: string
    sql: ${TABLE}.file_name ;;
    description: "File name of the json file that is uploaded to S3 with the summary report data"
  }

  dimension: report_timezone {
    type: string
    sql: ${TABLE}.report_timezone ;;
    description: "Timezone for summary report generation"
  }

  dimension: row_limit {
    type: number
    sql: ${TABLE}.row_limit ;;
    description: "Limit of number of rows that are displayed in the summary report"
  }

  dimension: num_results {
    type: number
    sql: ${TABLE}.num_results ;;
    description: "Number of results returned to summary report from the backend query.
    Note, this number can be larger than `limit`."
  }

  dimension: num_rows {
    type: number
    sql: ${TABLE}.num_rows ;;
    description: "Number of rows displayed in summary report.
    Note, this number cannot be larger than `limit`."
  }

  dimension: query_offset {
    type: number
    sql: ${TABLE}.query_offset ;;
    description: "Offset used in backend query to populate summary report"
  }

  dimension: num_invoices {
    type: number
    sql: ${TABLE}.num_invoices ;;
    description: "Number of invoices from invoices data associated with summary report using summary report input parameters"
  }

  dimension: is_all_results_lt_eq_limit {
    type: yesno
    sql: ${TABLE}.is_all_results_lt_eq_limit ;;
    description: "Whether or not all results returned from the backend are within the summary report limit.

    Basically, if `num_results <= row_limit`"
  }

  dimension: is_invoice_status_filter_used {
    type: yesno
    sql: ${TABLE}.is_invoice_status_filter_used ;;
    description: "Whether or not an invoice status filter is used to generate summary report"
  }

  dimension: is_due_date_range_filter_used {
    type: yesno
    sql: ${TABLE}.is_due_date_range_filter_used ;;
    description: "Whether or not a due date range filter is used to generate summary report"
  }

  dimension: is_processed_date_range_filter_used {
    type: yesno
    sql: ${TABLE}.is_processed_date_range_filter_used ;;
    description: "Whether or not a processed date range filter is used to generate summary report"
  }

  dimension: is_paid_date_range_filter_used {
    type: yesno
    sql: ${TABLE}.is_paid_date_range_filter_used ;;
    description: "Whether or not a paid date range filter is used to generate summary report"
  }

  dimension: is_issued_date_range_filter_used {
    type: yesno
    sql: ${TABLE}.is_issued_date_range_filter_used ;;
    description: "Whether or not a issued date range filter is used to generate summary report"
  }

  dimension: is_contract_oids_filter_used {
    type: yesno
    sql: ${TABLE}.is_contract_oids_filter_used ;;
    description: "Whether or not a contract oids filter is used to generate summary report"
  }

  dimension: is_contract_ids_filter_used {
    type: yesno
    sql: ${TABLE}.is_contract_ids_filter_used ;;
    description: "Whether or not a contract ids filter is used to generate summary report"
  }

  dimension: is_generated_using_custom_field_input {
    type: yesno
    sql: ${TABLE}.is_generated_using_custom_field_input ;;
    description: "Whether or not the invoice summary report was generated using custom field filters.

    These custom field filters are dynamic and unique to a given organization.
    Thus, it is complex to model out every potentially possible custom field filter.

    In light of this, we can just flag reports generated using custom fields and filter out downstream if desired."
  }

  dimension: is_counts_equal {
    type: yesno
    sql: ${TABLE}.is_counts_equal ;;
    description: "Whether or not the count of invoices returned are equal when comparing summary reports and invoice data"
  }

  dimension_group: created {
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when the summary report was created.
    This is derived from the `parameters` found in the source summary report json blob."
  }

  dimension_group: input_due_date_range_from {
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
    sql: ${TABLE}.input_due_date_range_from_at ;;
    description: "Timestamp for the summary report input filter invoice due date range start"
  }

  dimension_group: input_due_date_range_to {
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
    sql: ${TABLE}.input_due_date_range_to_at ;;
    description: "Timestamp for the summary report input filter invoice due date range end"
  }

  dimension_group: input_processed_date_range_from {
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
    sql: ${TABLE}.input_processed_date_range_from_at ;;
    description: "Timestamp for the summary report input filter invoice processed date range start"
  }

  dimension_group: input_processed_date_range_to {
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
    sql: ${TABLE}.input_processed_date_range_to_at ;;
    description: "Timestamp for the summary report input filter invoice processed date range end"
  }

  dimension_group: input_paid_date_range_from {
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
    sql: ${TABLE}.input_paid_date_range_from_at ;;
    description: "Timestamp for the summary report input filter invoice paid date range start"
  }

  dimension_group: input_paid_date_range_to {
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
    sql: ${TABLE}.input_paid_date_range_to_at ;;
    description: "Timestamp for the summary report input filter invoice paid date range end"
  }

  dimension_group: input_issued_date_range_from {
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
    sql: ${TABLE}.input_issued_date_range_from_at ;;
    description: "Timestamp for the summary report input filter invoice issued date range start"
  }

  dimension_group: input_issued_date_range_to {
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
    sql: ${TABLE}.input_issued_date_range_to_at ;;
    description: "Timestamp for the summary report input filter invoice issued date range end"
  }

  dimension: input_invoice_statuses {
    type: string
    sql: ${TABLE}.input_invoice_statuses ;;
    description: "Array of string invoice statuses used for the summary report input filter"
  }

  dimension: input_contract_oids {
    type: string
    sql: ${TABLE}.input_contract_oids ;;
    description: "Array of string contract oids used for the summary report input filter"
  }

  dimension: input_contract_ids {
    type: string
    sql: ${TABLE}.input_contract_ids ;;
    description: "Array of string numeric contract ids used for the summary report input filter"
  }

  dimension: platform_invoice_ids {
    type: string
    sql: ${TABLE}.platform_invoice_ids ;;
    description: "Array of invoice ids from invoices data that are associated with summary report using summary report input parameters"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
