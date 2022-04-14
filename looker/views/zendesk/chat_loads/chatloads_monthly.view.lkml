view: chatloads_monthly{
  derived_table: {
    sql: select * from dbt_zendesk_support.zd_chatloads_monthly
      ;;
  }

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  dimension: month {
    type: date
    sql: ${TABLE}."MONTH" ;;
  }

  dimension: team_name {
    type: string
    sql: ${TABLE}."TEAM_NAME" ;;
  }

  dimension: counts {
    type: number
    hidden: yes
    sql: ${TABLE}."COUNTS" ;;
  }

  measure: total_counts {
    type: sum
    precision: 2
    value_format: "#,##0"
    sql: ${counts} ;;
  }

  set: detail {
    fields: [month, team_name, counts, total_counts]
  }
}
