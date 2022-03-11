view: feedbacks {

sql_table_name: "DBT_PLAYVOX"."PV_FEEDBACKS"  ;;

dimension: evaluation_id {
  type: string
  hidden: yes
  group_label: "Feedbacks"
  sql: ${TABLE}."EVALUATION_ID" ;;
}

  dimension: feedback_key {
    type: string
    hidden: yes
    primary_key: yes
    group_label: "Feedbacks"
    sql: ${TABLE}."FEEDBACK_KEY" ;;
  }

dimension: answer_id {
  hidden:  yes
  type: string
  group_label: "Feedbacks"
  sql: ${TABLE}."ANSWER_ID" ;;
}

dimension: feedback {
  type: string
  group_label: "Feedbacks"
  sql: ${TABLE}."VALUE" ;;
}


######### CUSTOM DIMENSIONS ################

######### MEASURES ################

 #  measure: count {
 #    type: count
 #    group_label: "Feedbacks"
 #    drill_fields: []
 #  }

 }
