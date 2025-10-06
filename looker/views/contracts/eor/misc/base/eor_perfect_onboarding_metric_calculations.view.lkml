view: eor_perfect_onboarding_metric_calculations {
  sql_table_name:
   -- if dev -- dev_analytics.eor.eor_perfect_onboarding_metric_calculations
   -- if prod -- analytics.eor.eor_perfect_onboarding_metric_calculations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'COSTANZA_FERRARIS' ;;
## Created date:07/04/25;;
## Updated date:07/04/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: contract_oid {
    type: string
    primary_key: yes
    sql: ${TABLE}.contract_oid ;;
    description: "OID of the EOR contract. Unique identifier of the contract and FK to other tables."
  }

  dimension_group: eor_signed_ea_at {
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
    sql: ${TABLE}.eor_signed_ea_at ;;
    description: "Timestamp when the contract is countersigned by Deel. It is the moment we consider the onboarding is completed."
  }

  dimension: speed_onboarding_duration {
    type: number
    sql: ${TABLE}.speed_onboarding_duration ;;
    description: "Score between 1 and 3 based on the duration in days of the onboarding, from employee sign-up until Deel countersigns the contract."
  }

  dimension: speed_start_date_delayed {
    type: number
    sql: ${TABLE}.speed_start_date_delayed ;;
    description: "Score between 1 and 3 based on the start date delay of the contract, either by client request or due to onboarding not completed in time."
  }

  dimension: support_opened_tickets {
    type: number
    sql: ${TABLE}.support_opened_tickets ;;
    description: "Score between 1 and 3 based on the number of tickets the employee opened during onboarding."
  }

  dimension: support_ai_conv {
    type: number
    sql: ${TABLE}.support_ai_conv ;;
    description: "Score between 1 and 3 based on the percentage of AI conversations resolved without intervention from an agent."
  }

  dimension: support_ai_conv_feedback {
    type: number
    sql: ${TABLE}.support_ai_conv_feedback ;;
    description: "Score between 1 and 3 based on the satisfaction score and feedback from AI conversations."
  }

  dimension: satisfaction_csat {
    type: number
    sql: ${TABLE}.satisfaction_csat ;;
    description: "Score between 1 and 3 based on the CSAT score from the employee."
  }

  dimension: satisfaction_nps {
    type: number
    sql: ${TABLE}.satisfaction_nps ;;
    description: "Score between 1 and 3 based on the score from the onboarding NPS survey."
  }

  dimension: accuracy_redlines {
    type: number
    sql: ${TABLE}.accuracy_redlines ;;
    description: "Score between 1 and 3 based on the number of redlines opened during the onboarding."
  }

  dimension: accuracy_amendments {
    type: number
    sql: ${TABLE}.accuracy_amendments ;;
    description: "Score between 1 and 3 based on the number of amendments opened during the onboarding."
  }

  dimension: accuracy_doc_rejections {
    type: number
    sql: ${TABLE}.accuracy_doc_rejections ;;
    description: "Score between 1 and 3 based on the number of document rejections during the onboarding."
  }

  dimension: speed_score {
    type: number
    sql: ${TABLE}.speed_score ;;
    description: "Score between 1 and 3 based on the speed of onboarding, computed as a weighted average of speed_onboarding_duration and speed_start_date_delayed."
  }

  dimension: support_score {
    type: number
    sql: ${TABLE}.support_score ;;
    description: "Score between 1 and 3 based on support metrics, computed as weighted average of support_opened_tickets, support_ai_conv, and support_ai_conv_feedback."
  }

  dimension: satisfaction_score {
    type: number
    sql: ${TABLE}.satisfaction_score ;;
    description: "Score between 1 and 3 based on satisfaction metrics, computed as weighted average of satisfaction_csat and satisfaction_nps if both are available, or using the available one."
  }

  dimension: accuracy_score {
    type: number
    sql: ${TABLE}.accuracy_score ;;
    description: "Score between 1 and 3 based on accuracy metrics, computed as weighted average of accuracy_redlines, accuracy_amendments, and accuracy_doc_rejections."
  }

  dimension: final_score {
    type: number
    sql: ${TABLE}.final_score ;;
    description: "Score between 1 and 3 based on the scores of each category, computed as weighted average of speed_score, support_score, satisfaction_score, and accuracy_score."
  }

  dimension: final_score_based_on_worst_category {
    type: number
    sql: ${TABLE}.final_score_based_on_worst_category ;;
    description: "Score between 1 and 3 based on the lowest score among all categories."
  }

#}

}
