include: "/looker/views/dbt_sales/base/sales_survey_typeform.view.lkml"


view: +sales_survey_typeform {

  measure: count_answers {
    type: count_distinct
    value_format_name: decimal_0
    sql: ${response_id} ;;
    group_label: "Counts"
    description: "Number of Answers"
  }

  measure: average_answer {
    type: average
    sql: CASE
          WHEN TRY_CAST(${question_answer} AS DOUBLE) IS NOT NULL THEN ${question_answer}
       END ;;
    value_format_name: decimal_2
    group_label: "Counts"
    description: "Average Answer for numerical questions"
  }

}
