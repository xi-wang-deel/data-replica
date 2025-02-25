include: "../base/satisfaction_rating.view.lkml"
view: +satisfaction_rating {
  ##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:04/05/24;;
## Updated date:04/05/24;;
## Description:" Extension of satisfaction rating base view ";;

#}

##################
#------SETS------#
##################

#{

 set: csat_detail {
   fields: [ticket_id , tickets.created_date, tickets.status, csat_source, tickets.via_channel, tickets.subject, csat_agent_name, csat_score, csat_answer1, csat_additional_feedback, is_dsat_remediated_in_followup]
 }

#}

##################
#---PARAMETERS---#
##################

#{
  parameter: timeframe_picker {
    label: "Date Aggregation"
    group_label: "2 - CSAT Submitted At Timeframes"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_inserted_at {
    label: "Dynamic Timeframe Submitted"
    group_label: "2 - CSAT Submitted At Timeframes"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${csat_inserted_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${csat_inserted_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${csat_inserted_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${csat_inserted_at_quarter})
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters -  Inserted At."
  }


#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: csat_score_categories {
    group_label: "0 - CSAT Details"
    type: number
    sql: case
            when ${csat_score} in ('1','2') then 'Negative'
            when ${csat_score} in ('3') then 'Neutral'
            when ${csat_score} in ('4','5') then 'Positive'
            end;;
    description: "Defines Negative, Neutral & Positive Categories for  CSAT"
  }

  dimension_group: csat_cohort_week_number {
    group_label: "1 - CSAT Agent"
    type: duration
    intervals: [week]
    sql_start: ${csat_agent_cohort_starting_flag_raw};;
    sql_end: ${tickets.created_raw};;
    description: "The week age between the Agent finished Oboarding and the tickets creation"
  }

  dimension: csat_agent_cohort_flag_solved {
    group_label: "1 - CSAT Agent"
    type: yesno
    sql:  ${TABLE}.csat_cohort_starting_flag > ${tickets_history_fact.solved_raw};;
    description: "True if Cohort starting timestamp for agent who received the CSAT is before the ticket was solved(3 weeks bandwith)"
  }

  dimension: is_csat_score_1_or_2 {
    label: "Is CSAT Score Negative(1&2)?"
    group_label: "0 - CSAT Details"
    type: yesno
    hidden: yes
    sql: ${csat_score} in ('1','2');;
    drill_fields: [csat_detail*]
    description: "Flags if CSAT score is negative(1,2)"
  }

  dimension: is_csat_score_3 {
    label: "Is CSAT Score Neutral(3)?"
    group_label: "0 - CSAT Details"
    type: yesno
    hidden: yes
    sql: ${csat_score} in ('3');;
    drill_fields: [csat_detail*]
    description: "Flags if CSAT score is neutral(3)"
  }

  dimension: is_csat_score_4_or_5 {
    label: "Is CSAT Score Positive(4&5)?"
    group_label: "0 - CSAT Details"
    type: yesno
    hidden: yes
    sql: ${csat_score} in ('4','5');;
    drill_fields: [csat_detail*]
    description: "Flags if CSAT score is positive(4,5)"
  }

  dimension: is_csat_non_positive {
    label: "Is CSAT Score Non Positive(1,2,3)?"
    group_label: "0 - CSAT Details"
    type: yesno
    hidden: yes
    sql: ${csat_score} in ('1', '2', '3');;
    drill_fields: [csat_detail*]
    description: "Flags if CSAT score of 1, 2 or 3"
  }


#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    label: "Count"
    type: count
    drill_fields: [csat_detail*]
  }

  measure: count_csat_responses {
    type: sum
    group_label: "0 - CSAT Details"
    sql: case when ${csat_score} is not null then 1 else 0 end;;
    drill_fields: [csat_detail*]
    description: "Count tickets with CSAT score"
  }

  measure: avg_csat_score {
    group_label: "0 - CSAT Details"
    type: average
    sql: ${csat_score} ;;
    value_format_name: decimal_1
    drill_fields: [csat_detail*]
  }

  measure: pct_csat_responses {
    label: "% CSAT response rate"
    group_label: "0 - CSAT Details"
    type: number
    sql: ${count_csat_responses} / nullif(${count}, 0) ;;
    value_format_name: percent_1
    drill_fields: [csat_detail*]
  }

  measure: count_csat_score_1_or_2  {
    label: "Count w/Csat 1 or 2"
    group_label: "0 - CSAT Details"
    type: count_distinct
    filters: {
      field: is_csat_score_1_or_2
      value: "Yes"
    }
    sql: ${ticket_id};;
    drill_fields: [csat_detail*]
    description: "Count distinct tickets with CSAT score of 1 or 2"
  }

  measure: count_csat_score_3  {
    label: "Count w/Csat 3"
    group_label: "0 - CSAT Details"
    type: count_distinct
    filters: {
      field: is_csat_score_3
      value: "Yes"
    }
    sql: ${ticket_id};;
    drill_fields: [csat_detail*]
    description: "Count distinct tickets with CSAT score of 3"
  }

  measure: count_csat_score_4_or_5  {
    label: "Count w/Csat 4 or 5"
    group_label: "0 - CSAT Details"
    type: count_distinct
    filters: {
      field: is_csat_score_4_or_5
      value: "Yes"
    }
    sql: ${ticket_id};;
    drill_fields: [csat_detail*]
    description: "Count distinct tickets with CSAT score of 4 or 5"
  }

  measure: count_csat_score_1_2_or_3  {
    label: "Count w/Csat Non-Positive (1,2,3)"
    group_label: "0 - CSAT Details"
    type: count_distinct
    filters: {
      field: is_csat_non_positive
      value: "Yes"
    }
    sql: ${ticket_id};;
    drill_fields: [csat_detail*]
    description: "Count distinct tickets with CSAT score of 1, 2 or 3"
  }

  measure: pct_csat_score_negative {
    label: "% w/Csat 1 or 2"
    group_label: "0 - CSAT Details"
    type: number
    sql: ${count_csat_score_1_or_2}/nullif(${count_csat_responses},0) *100;;
    value_format_name: decimal_1
    drill_fields: [csat_detail*]
    description: "Percentage total tickets with CSAT score of 1 or 2"
  }

  measure: pct_csat_score_neutral {
    label: "% w/Csat 3"
    group_label: "0 - CSAT Details"
    type: number
    sql: ${count_csat_score_3}/nullif(${count_csat_responses},0) *100;;
    value_format_name: decimal_1
    drill_fields: [csat_detail*]
    description: "Percentage total tickets with CSAT score of 3"
  }

  measure: pct_csat_score_positive {
    label: "% w/Csat 4 or 5"
    group_label: "0 - CSAT Details"
    type: number
    sql: ${count_csat_score_4_or_5}/nullif(${count_csat_responses},0) *100;;
    value_format_name: decimal_1
    drill_fields: [csat_detail*]
    description: "Percentage total tickets with CSAT score of 4 or 5"
  }

  measure: pct_csat_non_positive {
    label: "% w/Csat Non-Positive (1,2,3)"
    group_label: "0 - CSAT Details"
    type: number
    sql:${count_csat_score_1_2_or_3}/nullif(${count_csat_responses},0) *100;;
    value_format_name: decimal_1
    drill_fields: [csat_detail*]
    description: "Percentage total tickets with CSAT score of 1, 2 or 3"
  }


#}

}
