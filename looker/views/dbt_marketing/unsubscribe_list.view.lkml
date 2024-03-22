view: unsubscribe_list {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_marketing.unsubscribe_list
    -- if prod -- analytics.dbt_marketing.unsubscribe_list
    ;;

    dimension: email {
      type: string
      sql: ${TABLE}."EMAIL" ;;
    }

    dimension: channel {
      type: string
      sql: ${TABLE}."CHANNEL" ;;
    }

    dimension_group: unsubscribe_time {
      type: time
      timeframes: [
        raw,
        date,
        week,
        month,
        quarter,
        year
      ]
      convert_tz: no
      datatype: date
      sql: ${TABLE}."UNSUBSCRIBE_TIME" ;;
    }

    dimension_group: first_unsubscribe_time {
      type: time
      timeframes: [
        raw,
        date,
        week,
        month,
        quarter,
        year
      ]
      convert_tz: no
      datatype: date
      sql: ${TABLE}."FIRST_UNSUBSCRIBE_TIME" ;;
    }

    measure: count {
      type: count
      drill_fields: []
    }
  }
