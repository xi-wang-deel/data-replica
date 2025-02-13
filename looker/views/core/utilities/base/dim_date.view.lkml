view: dim_date {
  sql_table_name:
    -- if dev -- dev_analytics.utils.dim_date
    -- if prod -- analytics.utils.dim_date
    ;;

  dimension: date {
    primary_key: yes
    type: date
    sql: ${TABLE}."DATE" ;;
  }

  dimension_group: date_time {
    type: time
    timeframes: [
      raw,
      time,
      date,
      day_of_week,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."DATE_TIME" ;;
  }

  dimension: day {
    type: number
    sql: ${TABLE}."DAY" ;;
  }

  dimension: day_of_week {
    type: number
    sql: ${TABLE}."DAY_OF_WEEK" ;;
  }

  dimension: day_of_year {
    type: number
    sql: ${TABLE}."DAY_OF_YEAR" ;;
  }

  dimension: month {
    type: number
    sql: ${TABLE}."MONTH" ;;
  }

  dimension: month_name {
    type: string
    sql: ${TABLE}."MONTH_NAME" ;;
  }

  dimension: quarter {
    type: number
    sql: ${TABLE}."QUARTER" ;;
  }

  dimension: week_of_year {
    type: number
    sql: ${TABLE}."WEEK_OF_YEAR" ;;
  }

  dimension: year {
    type: number
    sql: ${TABLE}."YEAR" ;;
  }

  dimension: is_week_last_day_or_now {
    type: number
    sql: ${TABLE}."IS_WEEK_LAST_DAY_OR_NOW" ;;
  }

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
  }

  dimension: is_quarter_last_day_or_now {
    type: number
    sql: ${TABLE}."IS_QUARTER_LAST_DAY_OR_NOW" ;;
  }

  dimension: is_year_last_day_or_now {
    type: number
    sql: ${TABLE}."IS_YEAR_LAST_DAY_OR_NOW" ;;
  }

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    allowed_value: { value: "Year" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_date {
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then ${date_time_date}
        when {% parameter timeframe_picker %} = 'Week' then ${date_time_week}
        when {% parameter timeframe_picker %} = 'Month' then ${date_time_month}
        when {% parameter timeframe_picker %} = 'Quarter' then ${date_time_quarter}
        when {% parameter timeframe_picker %} = 'Year' then ${date_time_year}
      end ;;
  }

  measure: count {
    type: count
    drill_fields: [month_name]
  }


}
