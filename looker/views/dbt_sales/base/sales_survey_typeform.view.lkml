view: sales_survey_typeform {
  sql_table_name:
   -- if dev -- dev_analytics.sales.typeform_question_answers
   -- if prod -- analytics.sales.typeform_question_answers
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MIGUEL_CHAMBEL' ;;
## Created date:12/04/24;;
## Updated date:12/04/24;;
## Description:Report for Typeform surveys. This View is particulary made for Sales Satisfaction Survey but can be expanded to other Surveys if needed;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Combination of question id and answer id"
  }

  dimension: response_id {
    type: string
    sql: ${TABLE}.response_id ;;
    description: "Each survey session corresponds to a response id"
  }

  dimension: survey_id {
    type: string
    sql: ${TABLE}.survey_id ;;
    description: "ID of the survey"
    link: {
      label: "Typeform Survey link"
      url: "https://deelaffiliates.typeform.com/to/{{ value }}"
    }
  }

  dimension: survey_title {
    type: string
    sql: ${TABLE}.survey_title ;;
    description: "Survey Title"
  }

  dimension: question_id {
    type: string
    sql: ${TABLE}.question_id ;;
    description: "ID of the Question"
  }

  dimension: question_title {
    type: string
    sql: ${TABLE}.question_title ;;
    description: "Question Title"
  }

  dimension: question_choice_id {
    type: string
    sql: ${TABLE}.question_choice_id ;;
    description: "Id of the choice for multiple choice question"
  }

  dimension: question_choice_title {
    type: string
    sql: ${TABLE}.question_choice_title ;;
    description: "Name of the choice for multiple choice question"
  }

  dimension: question_answer {
    type: string
    sql: ${TABLE}.question_answer ;;
    description: "Answer provided"
  }

#}

}
