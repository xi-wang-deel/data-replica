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

  dimension: cluster_id {
    type: string
    sql: ${TABLE}.cluster_id ;;
    description: "Cluster ID of the ticket for this period (hashed for uniqueness)"
    link: {
      label: "Explore cluster"
      url: "/explore/zendesk/tickets?fields=clustering.cluster_details*&f[clustering.cluster]={{ value }}"
    }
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

  # Explore cluster's tickets (temp)
  set: cluster_details {
    fields: [tickets.id, tickets.last_chat_load_root_cause,
             is_clustered, cluster_id, keywords.problem_statement]
  }
}
