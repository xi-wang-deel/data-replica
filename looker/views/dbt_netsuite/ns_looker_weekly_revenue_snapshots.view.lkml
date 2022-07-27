view: ns_looker_weekly_revenue_snapshots {
  sql_table_name: "DBT_NETSUITE"."NS_LOOKER_WEEKLY_REVENUE_SNAPSHOTS"
    ;;

  dimension: unique_key {
    hidden: yes
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension: comparison_outcome {
    type: string
    sql: ${TABLE}."COMPARISON_OUTCOME" ;;
  }

  dimension_group: revenue_month {
    type: time
    timeframes: [
      date
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."REVENUE_MONTH" ;;
  }

  dimension: revenue_stream_id {
    type: number
    sql: ${TABLE}."REVENUE_STREAM_ID" ;;
  }

  dimension_group: run_timestamp {
    type: time
    timeframes: [
      date
    ]
    sql: ${TABLE}."RUN_TIMESTAMP" ;;
  }

  measure: looker_revenue {
    type: sum
    sql: ${TABLE}."LOOKER_REVENUE" ;;
  }

  measure: ns_revenue {
    type: sum
    sql: ${TABLE}."NS_REVENUE" ;;
  }

  measure: pct_looker_matched {
    type:  number
    sql: sum(case when comparison_outcome = '1) Match' then ${TABLE}."LOOKER_REVENUE" end) /
      sum(sum(${TABLE}."LOOKER_REVENUE")) over(partition by ${revenue_stream_id}, ${run_timestamp_date});;
  }

  measure: pct_ns_matched {
    type:  number
    sql: sum(case when comparison_outcome = '1) Match' then ${TABLE}."NS_REVENUE" end) /
      sum(sum(${TABLE}."NS_REVENUE")) over(partition by ${revenue_stream_id}, ${run_timestamp_date});;
  }
}
