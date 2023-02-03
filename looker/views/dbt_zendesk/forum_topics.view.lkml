 #include: "forum_topics.view.lkml"
 #
 #
 #
 #view: forum_topics {
 #  sql_table_name: dbt_zendesk_support.zd_forum_topics ;;
 #
 #  dimension: id {
 #    primary_key: yes
 #    type: number
 #    sql: ${TABLE}.id ;;
 #  }
 #
 #  dimension: description {
 #    type: string
 #    sql: ${TABLE}.description ;;
 #  }
 #
 #  dimension: name {
 #    type: string
 #    sql: ${TABLE}.name ;;
 #  }
 #
 #  measure: count {
 #    type: count
 #    drill_fields: [id, name, tickets.count]
 #  }
 #}
#
