view: deel_mobility_via_additional_questions {
  sql_table_name: "DBT_MOBILITY"."DEEL_MOBILITY_VIA_ADDITIONAL_QUESTIONS"
    ;;
  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: string
    sql: ${TABLE}."ID" ;;
  }

  dimension: answer {
    type: string
    sql: ${TABLE}."ANSWER" ;;
  }

  dimension: is_answered {
    type: yesno
    sql: case when ${answered_date} is not null then true else false end ;;
  }

  dimension_group: answered {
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
    sql: ${TABLE}."ANSWERED_AT" ;;
  }

  dimension: assessment_id {
    type: string
    sql: ${TABLE}."ASSESSMENT_ID" ;;
  }

  dimension_group: created {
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: question {
    type: string
    sql: ${TABLE}."QUESTION" ;;
  }

  dimension_group: updated {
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

############ Measures ###################

  measure: count {
    type: count
    drill_fields: [id]
  }

  measure: count_answered {
    type: count
    filters: [is_answered: "true"]
  }

  measure: time_to_answer {
    type: number
    sql: datediff(hour,${created_date}, ${answered_date}) ;;
  }
}
