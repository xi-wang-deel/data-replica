view: clustering_representative_words {
  sql_table_name: dbt_machine_learning.zd_clustering_words ;;

  dimension: cluster_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.cluster_id ;;
    description: "Cluster ID"
  }

  dimension: cluster_representative_words {
    type: string
    sql: ${TABLE}.cluster_representative_words ;;
    description: "Words best describing the cluster"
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
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
