view: fact_intryc_questions_scores {
  sql_table_name:
   -- if dev -- dev_analytics.ops.fact_intryc_questions_scores
   -- if prod -- analytics.ops.fact_intryc_questions_scores
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:08/12/24;;
## Updated date:08/12/24;;
## Description:' Table from  S3 Bucket with Intryc Customer Service QA scorecard questions data. ';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: evaluation_score_id {
    group_label: "1 - Questions Details"
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.evaluation_score_id ;;
    description: "Unique identifier for each score given to a question within the evaluation. This ID allows for detailed tracking of scores for individual questions.
    tests:
    - unique
    - not_null"
  }

  dimension: evaluation_id {
    group_label: "1 - Questions Details"
    hidden: yes
    type: string
    sql: ${TABLE}.evaluation_id ;;
    description: "Unique identifier that links the question score to a specific evaluation. This ID ensures that each question score is correctly associated with its parent evaluation."
  }

  dimension: criterion_name {
    group_label: "1 - Questions Details"
    type: string
    sql: ${TABLE}.criterion_name ;;
    description: "The specific criterion or question being evaluated. This field identifies what aspect of the agent's performance is being scored."
  }

  dimension: criterion_group {
    group_label: "1 - Questions Details"
    type: string
    sql: ${TABLE}.criterion_group ;;
    description: "The group or category under which the criterion (question) falls. This field helps organize and categorize the evaluation criteria for better analysis."
  }

  dimension: criterion_root_cause {
    group_label: "1 - Questions Details"
    type: string
    sql: ${TABLE}.criterion_root_cause ;;
    description: "The root cause under which the criterion (question) falls. This field helps organize and categorize the evaluation criteria for a specific root cause."
  }

  dimension: question_mode {
    group_label: "1 - Questions Details"
    type: string
    sql: ${TABLE}.question_mode ;;
    description: "The mode or format in which the question was presented or evaluated. This field describes how the question was structured in the evaluation."
  }

  dimension: selected_rating_name {
    group_label: "1 - Questions Details"
    type: string
    sql: ${TABLE}.selected_rating_name ;;
    description: "The name or label of the rating selected for the specific question. This field identifies the qualitative rating associated with the question score."
  }

  dimension: question_comment {
    group_label: "1 - Questions Details"
    type: string
    sql: ${TABLE}.question_comment ;;
    description: "Comments or feedback provided by the evaluator for the specific question or criterion. This field captures qualitative feedback related to that particular aspect of the agent's performance."
  }

  dimension: question_score {
    group_label: "1 - Questions Details"
    type: number
    sql: ${TABLE}.question_score ;;
    description: "The actual score awarded to the agent for the specific question or criterion. This score is based on the agent's performance as evaluated by the reviewer."
  }

  dimension: max_question_score {
    group_label: "1 - Questions Details"
    type: number
    sql: ${TABLE}.max_question_score ;;
    description: "The maximum possible score that can be awarded for the specific question. This field sets the upper limit for the rating scale of that question."
  }

  dimension: is_required {
    label: "Is Required?"
    group_label: "1 - Questions Details"
    type: yesno
    sql: ${TABLE}.is_required ;;
    description: "Indicates whether the question or criterion is mandatory to be rated in the evaluation. This field is also typically a boolean value (true/false)."
  }

  dimension: is_rating_skipped {
    label: "Is Rating Skipped?"
    group_label: "1 - Questions Details"
    type: yesno
    sql: ${TABLE}.is_rating_skipped ;;
    description: "Indicates whether the rating for a particular question was skipped by the evaluator. This field is typically a boolean value (true/false)."
  }

#}

}
