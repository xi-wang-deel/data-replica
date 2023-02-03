# #include: "tickets_field_option.view.lkml"
 #
 #
 #view: tickets_field_option {
 #  sql_table_name: dbt_zendesk_support.zd_tickets_field_option ;;
 #
 #  #dimension: default {
 #  #  type: yesno
 #  #  sql: ${TABLE}.``default`` ;;
 #  #}
 #
 #  dimension: name {
 #    type: string
 #    sql: ${TABLE}.name ;;
 #  }
 #
 #  dimension: value {
 #    type: string
 #    sql: ${TABLE}.value ;;
 #  }
 #
 #  measure: count {
 #    type: count
 #    drill_fields: [name]
 #  }
 #}
