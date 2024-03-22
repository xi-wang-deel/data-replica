view: manual_screenings_per_active_contractor {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.manual_screenings_per_active_contractor
    -- if prod -- analytics.dbt_product.manual_screenings_per_active_contractor
    ;;

  dimension_group: month {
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
    sql: CAST(${TABLE}."MONTH" AS TIMESTAMP_NTZ) ;;
  }



##### MEASURES #####


  measure: count {
    type: count
    drill_fields: []
  }

  measure: total_active_contractors {
    label: "Total Active contractors and EORs"
    type: sum
    sql: ${TABLE}."TOTAL_ACTIVE_CONTRACTORS" ;;
  }

  measure: total_screenings {
    label: "Total Manual Screenings"
    type: sum
    sql: ${TABLE}."TOTAL_SCREENINGS" ;;
  }

  measure: total_new_contractors_and_eor {
    label: "Total New contractors and EORs"
    type: sum
    sql: ${TABLE}."NEW_CONTRACTORS_AND_EOR" ;;
  }

  measure: screenings_per_active_contractors {
    label: "Screenings per Active contractors and EORs"
    type: number
    value_format: "0.00%"
    sql: ${total_screenings} / nullif(${total_active_contractors},0) ;;
  }

  measure: screenings_per_new_contractors {
    label: "Screenings per New contractors and EORs"
    type: number
    value_format: "0.00%"
    sql: ${total_screenings} / nullif(${total_new_contractors_and_eor},0) ;;
  }

}
