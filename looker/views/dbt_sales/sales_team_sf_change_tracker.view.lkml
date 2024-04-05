view: sales_team_sf_change_tracker {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_sales.sales_team_sf_change_tracker
    -- if prod -- analytics.dbt_sales.sales_team_sf_change_tracker
    ;;

    dimension_group: month {
      type: time
      timeframes: [
        date,
        week,
        month,
        quarter,
        year
      ]
      datatype: date
      sql: ${TABLE}."MONTH" ;;
    }

    dimension: name {
      type: string
      sql: ${TABLE}."NAME" ;;
    }

    dimension: type_of_change {
      type: string
      sql: ${TABLE}."TYPE_OF_CHANGE" ;;
    }

    dimension: previous_value {
      type: string
      sql: ${TABLE}."PREVIOUS_VALUE" ;;
    }

    dimension: new_value {
      type: string
      sql: ${TABLE}."NEW_VALUE" ;;
    }

    measure: revenue {
      type: sum
      sql: ${TABLE}."REVENUE" ;;
    }

  }
