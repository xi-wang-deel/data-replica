view: gong_scorecard {
  sql_table_name:
   -- if dev -- dev_analytics.sales.gong_scorecard
   -- if prod -- analytics.sales.gong_scorecard
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'SALES' ;;
## Created date:09/04/25;;
## Updated date:09/04/25;;
## Description:'All scorecards from Gong';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique identifier for each scorecard answer."
  }

  dimension: conversation_key {
    sql: ${TABLE}.conversation_key ;;
    hidden: yes
    description: "Identifier linking the answer to a specific conversation."
  }

  dimension: scorecard_giver_name {
    sql: ${TABLE}.scorecard_giver_name ;;
    description: "Full name of the scorecard giver (concatenation of first and last name)."
  }

  dimension: scorecard_giver_email {
    sql: ${TABLE}.scorecard_giver_email ;;
    description: "Email address of the scorecard giver."
  }

  dimension: scorecard_receiver_name {
    sql: ${TABLE}.scorecard_receiver_name ;;
    description: "Full name of the scorecard receiver (concatenation of first and last name)."
  }

  dimension: scorecard_receiver_email {
    sql: ${TABLE}.scorecard_receiver_email ;;
    description: "Email address of the scorecard receiver."
  }

  dimension: scorecard_name {
    sql: ${TABLE}.scorecard_name ;;
    description: "The name of the scorecard."
  }

  dimension: question_text {
    sql: ${TABLE}.question_text ;;
    description: "The text of the question asked in the scorecard."
    hidden: yes
  }

  dimension: answer_text {
    sql: ${TABLE}.answer_text ;;
    description: "The text of the answer."
    hidden: yes
  }

  dimension: answer_score {
    sql: ${TABLE}.answer_score ;;
    description: "The score of the answer."
    hidden: yes
  }

  dimension: has_scorecard {
    type: yesno
    label: "Has Scorecard evaluated?"
    sql: ${TABLE}.unique_key is not null ;;
  }

  dimension_group: answer_created {
    group_label: "Scorecard Dates"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.answer_created_date ;;
    description: "The timestamp on which the scorecard was created."
  }
#}

}
