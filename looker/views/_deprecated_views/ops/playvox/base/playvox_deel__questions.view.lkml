#view: playvox_deel__questions {
#  sql_table_name:
#    -- if dev -- @{dev_DATABASE}.@{playvox_SCHEMA}..playvox_deel__questions
#    -- if prod -- @{prod_DATABASE}.@{playvox_SCHEMA}..playvox_deel__questions
#    ;;
#
###################
##---VIEW ADMIN---#
###################
#
##{
#
### Owner:'JAVIER_GAMBOA' ;;
### Created date:11/03/21;;
### Updated date:11/03/23;;
### Description:' Table with Playvox questions & feedbacks aggregated table. ';;
#
##}
#
#
#
###################
##---DIMENSIONS---#
###################
#
##{
#  dimension: evaluation_id {
#    type: string
#    hidden: yes
#    group_label: "Questions"
#    sql: ${TABLE}."EVALUATION_ID" ;;
#  }
#
#  dimension: scorecard_id {
#    type: string
#    hidden: yes
#    group_label: "Questions"
#    sql: ${TABLE}."SCORECARD_ID" ;;
#  }
#
#  dimension: section_id {
#    hidden:  yes
#    type: string
#    group_label: "Questions"
#    sql: ${TABLE}."SECTION_ID" ;;
#  }
#
#  dimension: question_key {
#    type: string
#    hidden: yes
#    primary_key: yes
#    group_label: "Questions"
#    sql: ${TABLE}."QUESTION_KEY" ;;
#  }
#
#  dimension: question_name {
#    group_label: "Questions"
#    type: string
#    sql: ${TABLE}.question_name ;;
#    description: "Question Description"
#  }
#
#  dimension: question_remediation_tip {
#    group_label: "Questions"
#    type: string
#    sql: ${TABLE}.question_remediation_tip ;;
#    description: "Question Tip"
#  }
#
#  dimension: question_feedback {
#    group_label: "Questions"
#    type: string
#    sql: ${TABLE}.question_feedback ;;
#    description: "Answer feedback"
#  }
#
#  dimension: question_comment {
#    group_label: "Questions"
#    type: string
#    sql: ${TABLE}.question_comment ;;
#    description: "Answer Comment"
#  }
#
#  dimension: question_label {
#    group_label: "Questions"
#    type: string
#    sql: ${TABLE}.question_label ;;
#    description: "Scorecards answers label"
#  }
#
#  dimension: question_score {
#    group_label: "Questions"
#    type: string
#    sql: ${TABLE}.question_score ;;
#    description: "Answer Value"
#  }
#
#  dimension: question_max_score {
#    type: number
#    group_label: "Questions"
#    sql: ${TABLE}."QUESTION_MAX_SCORE" ;;
#    description: "Question Max Score Value"
#  }
#
##}
#
#
#
#}
#
