view: clustering {
  sql_table_name: dbt_machine_learning.zd_clustering ;;

  # This is a WIP to try and cluster tickets within a root cause to detect exactly the problem.

  dimension: ticket_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.ticket_id ;;
    description: "Ticket identifier"
  }

  dimension: is_clustered {
    type: yesno
    sql: ${TABLE}.is_clustered ;;
    description: "Whether the ticket is in a real cluster or in the leftovers group"
  }

  dimension: cluster {
    type: string
    sql: ${TABLE}.cluster ;;
    description: "Cluster of the ticket for this period (hashed for uniqueness)"
  }

  dimension_group: analysed_month {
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
    sql: ${TABLE}.analysed_month ;;
    description: "Month of analysis (clusters are computed on tickets for the 90 days preceding this date)"
  }

  dimension_group: saved {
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
    sql: ${TABLE}.saved_at ;;
    description: "Time at which clusters were computed"
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
