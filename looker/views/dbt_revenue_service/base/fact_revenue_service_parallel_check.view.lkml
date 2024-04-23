view: fact_revenue_service_parallel_check {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_revenue_service.fact_revenue_service_parallel_check
   -- if prod -- analytics.dbt_revenue_service.fact_revenue_service_parallel_check
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Kevyn Borges, Thomas Chan, GTM Analytics Team
## Created date: 2024-04-12
## Updated date: 2024-04-12
## Description: Parallel model created to compare the results between fact revenues and revenue service using revenue date, invoice_id and revenue_stream_id

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      invoice_id,
      revenue_stream_id,
      revenue_date,
      source,
      revenue_match,
      fact_revenue_service_parallel_check.match_source_category,
      revenue_fr,
      revenue_rs
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: revenue_unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}.revenue_unique_key ;;
    description: "Primary key using invoice_id, revenue_stream_id and revenue date"
  }

  dimension: revenue_stream_id {
    type: number
    sql: ${TABLE}.revenue_stream_id ;;
    description: "Revenue stream being checked between fact_revenues and revenue_service"
  }

  dimension: invoice_id {
    type: string
    sql: ${TABLE}.invoice_id ;;
    description: "Invoice_id being checked between fact_revenues and revenue_service"
    link: {
      label: "View all Revenues recognized based on the Invoice ID"
      url: "https://deel.cloud.looker.com/looks/6720?&f[fact_revenue_service_parallel_check.invoice_id]={{ value }}"
    }
  }

  dimension_group: revenue {
    type: time
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.revenue_date ;;
    description: "Revenue date being checked between fact_revenues and revenue_service"
  }

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Source of this revenue. If the revenue shows in revenue service and fact_revenues it will show both, othersise will show
    where this revenue is coming from."
  }

  dimension: revenue_match {
    type: yesno
    sql: ${TABLE}.revenue_match ;;
    description: "Boolean saying if revenue numbers match using a threshold of 5 cents since we might have slight difference due to fx rate"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    description: "Number of revenue entries based on the unique key (invoice_id, revenue_stream_id and revenue date)"
    drill_fields: [detail*]
  }

  measure: revenue_fr {
    type: sum
    label: "Sum Revenue FR"
    value_format_name: usd_0
    sql: ${TABLE}.revenue_fr ;;
    description: "Total amount of revenue (USD) in the fact revenues side"
    drill_fields: [detail*]
  }

  measure: revenue_rs {
    type: sum
    label: "Sum Revenue RS"
    value_format_name: usd_0
    sql: ${TABLE}.revenue_rs ;;
    description: "Total amount of revenue (USD) in the revenue service side"
    drill_fields: [detail*]
  }

  measure: revenue_delta {
    type: sum
    label: "Diff Revenue FR vs RS"
    value_format_name: usd_0
    sql: ${TABLE}.revenue_delta ;;
    description: "Difference in revenues (USD) from both side (fact revenues subtract revenue service)"
    drill_fields: [detail*]
  }

  measure: revenue_estimate {
    type: sum
    label: "Sum Revenue Estimate"
    value_format_name: usd_0
    sql: ${TABLE}.revenue_estimate ;;
    description: "A singular field to estimate the revenue (USD). Uses the fact revenues side first, but if that is missing, uses the revenue service side -- a loose assumption that fact revenues is correct"
    drill_fields: [detail*]
  }
#}

}
