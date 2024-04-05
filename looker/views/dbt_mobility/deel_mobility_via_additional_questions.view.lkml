view: deel_mobility_via_additional_questions {
    sql_table_name:
    -- if dev -- dev_analytics.dbt_mobility.deel_mobility_via_additional_questions
    -- if prod -- analytics.dbt_mobility.deel_mobility_via_additional_questions
    ;;

  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: string
    sql: ${TABLE}."ID" ;;
    label: "VIA Additional Question ID"
  }

  dimension: assessment_id {
    type: string
    sql: ${TABLE}."ASSESSMENT_ID" ;;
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

  dimension: answer {
    type: string
    sql: ${TABLE}."ANSWER" ;;
  }

  dimension: question {
    type: string
    sql: ${TABLE}."QUESTION" ;;
  }

  dimension: is_answered {
    type: yesno
    sql: case when ${answered_date} is not null then true else false end ;;
  }

############ Measures ###################

  measure: count {
    type: count
    drill_fields: [id]
  }

  measure: count_answered {
    type: count
    filters: [is_answered: "true"]
    label: "Number of answered questions"
  }

  measure: time_to_answer {
    type: number
    sql: datediff(hour,${created_date}, ${answered_date}) ;;
    description: "Number of hours from question created date and question answered date"
  }
}
