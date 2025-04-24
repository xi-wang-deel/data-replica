view: account_enriched {
  sql_table_name:
  -- if dev -- dev_analytics.sales.account_enriched
  -- if prod -- analytics.sales.account_enriched
  ;;

  dimension: account_id {
    type: string
    sql: ${TABLE}.account_id ;;
  }

  dimension: website {
    type: string
    sql: ${TABLE}.website ;;
  }

  dimension: num_employees_enriched {
    label: "# Employees"
    type: string
    sql: ${TABLE}.num_employees_enriched ;;
  }

  dimension: segment_enriched {
    label: "Segment"
    type: string
    sql: ${TABLE}.segment_enriched ;;
  }

  dimension: sub_segment_enriched {
    label: "Sub-Segment"
    type: string
    sql: ${TABLE}.sub_segment_enriched ;;
  }

  dimension: hq_country_name_enriched {
    label: "HQ Country"
    type: string
    sql: ${TABLE}.hq_country_name_enriched ;;
  }

  dimension: region {
    label: "HQ Region"
    type: string
    sql: ${TABLE}.region_enriched ;;
  }

  dimension: sub_region {
    label: "HQ Sub-Region"
    type: string
    sql: ${TABLE}.sub_region_enriched ;;
  }

}
