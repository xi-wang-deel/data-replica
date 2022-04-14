view: chatloads_30days {
  derived_table: {
    sql: select * from dbt_zendesk_support.zd_chatloads_30days
      ;;
  }

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  dimension: tag_name {
    type: string
    sql: ${TABLE}."TAG_NAME" ;;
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
    fields: [tag_name, team_name, counts, total_counts]
  }
}
