include: "/looker/views/dbt_zendesk/base/satisfaction_rating.view.lkml"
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

 set: l1_csat_detail {
   fields: [ticket_id , tickets.created_date, tickets.status, csat_source, tickets.via_channel, tickets.subject, l1_csat_agent_name, l1_csat_score, l1_csat_reason, l1_csat_agent_csat_followup, l1_csat_other_feedback]
 }

 set: l2_csat_detail {
   fields: [
     ticket_id,tickets.created_date, tickets.status, tickets.via_channel, requester.name, tickets.subject, assignee.name, groups.name,
     l2_csat_score, l2_csat_follow_up_answer, l2_csat_agent_email
   ]
 }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: l1_csat_score_categories {
    group_label: "L1 CSAT"
    type: number
    sql: case
            when ${l1_csat_score} in ('1','2') then 'Negative'
            when ${l1_csat_score} in ('3') then 'Neutral'
            when ${l1_csat_score} in ('4','5') then 'Positive'
            end;;
    description: "Defines Negative, Neutral & Positive Categories for L1 CSAT"
  }

  dimension_group: csat_cohort_week_number {
    group_label: "L1 CSAT"
    type: duration
    intervals: [week]
    sql_start: ${l1_csat_agent_cohort_starting_flag_raw};;
    sql_end: ${tickets.created_raw};;
    description: "The week age between the Agent finished Oboarding and the tickets creation"
  }

  dimension: csat_agent_cohort_flag_solved {
    group_label: "L1 CSAT"
    type: yesno
    sql:  ${TABLE}.csat_cohort_starting_flag > ${tickets_history_fact.solved_raw};;
    description: "True if Cohort starting timestamp for agent who received the CSAT is before the ticket was solved(3 weeks bandwith)"
  }

  dimension: is_l1_csat_score_1_or_2 {
    group_label: "L1 CSAT"
    type: yesno
    hidden: yes
    sql: ${l1_csat_score} in ('1','2');;
    drill_fields: [l1_csat_detail*]
    description: "Flags if L1 CSAT score is negative(1,2)"
  }

  dimension: is_l1_csat_score_3 {
    group_label: "L1 CSAT"
    type: yesno
    hidden: yes
    sql: ${l1_csat_score} in ('3');;
    drill_fields: [l1_csat_detail*]
    description: "Flags if L1 CSAT score is neutral(3)"
  }

  dimension: is_l1_csat_score_4_or_5 {
    group_label: "L1 CSAT"
    type: yesno
    hidden: yes
    sql: ${l1_csat_score} in ('4','5');;
    drill_fields: [l1_csat_detail*]
    description: "Flags if L1 CSAT score is positive(4,5)"
  }

  dimension: is_l1_csat_non_positive {
    group_label: "L1 CSAT"
    type: yesno
    hidden: yes
    sql: ${l1_csat_score} in ('1', '2', '3');;
    drill_fields: [l1_csat_detail*]
    description: "Flags if L1 CSAT score of 1, 2 or 3"
  }

  dimension: l2_csat_score_categories {
    group_label: "L2 CSAT"
    type: number
    sql: case
            when ${l2_csat_score} in ('1','2') then 'Negative'
            when ${l2_csat_score} in ('3') then 'Neutral'
            when ${l2_csat_score} in ('4','5') then 'Positive'
            end;;
    description: "Defines Negative, Neutral & Positive Categories for L2 CSAT"
  }

  dimension: is_l2_csat_score_1_or_2 {
    group_label: "L2 CSAT"
    type: yesno
    hidden: yes
    sql: ${l2_csat_score} in ('1','2');;
    drill_fields: [l2_csat_detail*]
    description: "Flags if L2 Csat score is negative(1,2)"
  }

  dimension: is_l2_csat_score_3 {
    group_label: "L2 CSAT"
    type: yesno
    hidden: yes
    sql: ${l2_csat_score} in ('3');;
    drill_fields: [l2_csat_detail*]
    description: "Flags if L2 Csat score is neutral(3)"
  }

  dimension: is_l2_csat_score_4_or_5 {
    group_label: "L23 CSAT"
    type: yesno
    hidden: yes
    sql: ${l2_csat_score} in ('4','5');;
    drill_fields: [l2_csat_detail*]
    description: "Flags if L2 Csat score is positive(4,5)"
  }

  dimension: is_l2_csat_non_positive {
    group_label: "L2 CSAT"
    type: yesno
    hidden: yes
    sql: ${l2_csat_score} in ('1', '2', '3');;
    drill_fields: [l2_csat_detail*]
    description: "Flags if L2 CSAT score of 1, 2 or 3"
  }


#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    label: "Count"
    type: count
    drill_fields: [l1_csat_detail*]
  }

  measure: count_l1_csat_responses {
    type: sum
    group_label: "L1 CSAT"
    sql: case when ${l1_csat_score} is not null then 1 else 0 end;;
    drill_fields: [l1_csat_detail*]
    description: "Count tickets with CSAT score"
  }

  measure: avg_l1_csat_score {
    group_label: "L1 CSAT"
    type: average
    sql: ${l1_csat_score} ;;
    value_format_name: decimal_1
    drill_fields: [l1_csat_detail*]
  }

  measure: pct_l1_csat_responses {
    group_label: "L1 CSAT"
    label: "% L1 CSAT response rate"
    type: number
    sql: ${count_l1_csat_responses} / nullif(${count}, 0) ;;
    value_format_name: percent_1
    drill_fields: [l1_csat_detail*]
  }

  measure: count_l1_csat_score_1_or_2  {
    group_label: "L1 CSAT"
    label: "Count L1 w/Csat 1 or 2"
    type: count_distinct
    filters: {
      field: is_l1_csat_score_1_or_2
      value: "Yes"
    }
    sql: ${ticket_id};;
    drill_fields: [l1_csat_detail*]
    description: "Count distinct tickets with CSAT score of 1 or 2"
  }

  measure: count_l1_csat_score_3  {
    group_label: "L1 CSAT"
    label: "Count L1 w/Csat 3"
    type: count_distinct
    filters: {
      field: is_l1_csat_score_3
      value: "Yes"
    }
    sql: ${ticket_id};;
    drill_fields: [l1_csat_detail*]
    description: "Count distinct tickets with CSAT score of 3"
  }

  measure: count_l1_csat_score_4_or_5  {
    group_label: "L1 CSAT"
    label: "Count L1 w/Csat 4 or 5"
    type: count_distinct
    filters: {
      field: is_l1_csat_score_4_or_5
      value: "Yes"
    }
    sql: ${ticket_id};;
    drill_fields: [l1_csat_detail*]
    description: "Count distinct tickets with CSAT score of 4 or 5"
  }

  measure: count_l1_csat_score_1_2_or_3  {
    group_label: "L1 CSAT"
    label: "Count L1 w/Csat Non-Positive (1,2,3)"
    type: count_distinct
    filters: {
      field: is_l1_csat_non_positive
      value: "Yes"
    }
    sql: ${ticket_id};;
    drill_fields: [l1_csat_detail*]
    description: "Count distinct tickets with CSAT score of 1, 2 or 3"
  }

  measure: pct_l1_csat_score_negative {
    group_label: "L1 CSAT"
    label: "% L1 w/Csat 1 or 2"
    type: number
    sql: ${count_l1_csat_score_1_or_2}/nullif(${count_l1_csat_responses},0) *100;;
    value_format_name: decimal_1
    drill_fields: [l1_csat_detail*]
    description: "Percentage total tickets with CSAT score of 1 or 2"
  }

  measure: pct_l1_csat_score_neutral {
    group_label: "L1 CSAT"
    label: "% L1 w/Csat 3"
    type: number
    sql: ${count_l1_csat_score_3}/nullif(${count_l1_csat_responses},0) *100;;
    value_format_name: decimal_1
    drill_fields: [l1_csat_detail*]
    description: "Percentage total tickets with CSAT score of 3"
  }

  measure: pct_l1_csat_score_positive {
    group_label: "L1 CSAT"
    label: "% L1 w/Csat 4 or 5"
    type: number
    sql: ${count_l1_csat_score_4_or_5}/nullif(${count_l1_csat_responses},0) *100;;
    value_format_name: decimal_1
    drill_fields: [l1_csat_detail*]
    description: "Percentage total tickets with CSAT score of 4 or 5"
  }

  measure: pct_l1_csat_non_positive {
    group_label: "L1 CSAT"
    label: "% L1 w/Csat Non-Positive (1,2,3)"
    type: number
    sql:${count_l1_csat_score_1_2_or_3}/nullif(${count_l1_csat_responses},0) *100;;
    value_format_name: decimal_1
    drill_fields: [l1_csat_detail*]
    description: "Percentage total tickets with CSAT score of 1, 2 or 3"
  }

  measure: count_l2_csat_responses {
   group_label: "L2 CSAT"
   type: sum
   sql: case when ${l2_csat_score} is not null then 1 else 0 end ;;
   drill_fields: [l2_csat_detail*]
 }

  measure: avg_l2_csat_score {
    group_label: "L2 CSAT"
    type: average
    sql: ${l2_csat_score} ;;
    value_format_name: decimal_1
    drill_fields: [l2_csat_detail*]
  }

  measure: pct_l2_csat_responses {
    group_label: "L2 CSAT"
    label: "% L2 CSAT response rate"
    type: number
    sql: ${count_l2_csat_responses} / nullif(${count}, 0) ;;
    value_format_name: percent_1
    drill_fields: [l2_csat_detail*]
  }

  measure: count_l2_csat_score_1_or_2  {
    group_label: "L2 CSAT"
    label: "Count L2 w/Csat 1 or 2"
    type: count_distinct
    filters: {
      field: is_l2_csat_score_1_or_2
      value: "Yes"
    }
    sql: ${ticket_id};;
    drill_fields: [l2_csat_detail*]
    description: "Counts if L2 Csat score is negative"
  }

  measure: count_l2_csat_score_3  {
    group_label: "L2 CSAT"
    label: "Count L2 w/Csat 3"
    type: count_distinct
    filters: {
      field: is_l2_csat_score_3
      value: "Yes"
    }
    sql: ${ticket_id};;
    drill_fields: [l2_csat_detail*]
    description: "Counts if L2 Csat score is neutral"
  }

  measure: count_l2_csat_score_4_or_5  {
    group_label: "L2 CSAT"
    label: "Count L2 w/Csat 4 or 5"
    type: count_distinct
    filters: {
      field: is_l2_csat_score_4_or_5
      value: "Yes"
    }
    sql: ${ticket_id};;
    drill_fields: [l2_csat_detail*]
    description: "Counts if L3 Csat score is positive"
  }

  measure: count_l2_csat_score_1_2_or_3  {
    group_label: "L2 CSAT"
    label: "Count L2 w/Csat Non-Positive (1,2,3)"
    type: count_distinct
    filters: {
      field: is_l2_csat_non_positive
      value: "Yes"
    }
    sql: ${ticket_id};;
    drill_fields: [l2_csat_detail*]
    description: "Count distinct tickets with CSAT score of 1, 2 or 3"
  }


  measure: pct_l2_csat_score_negative {
    group_label: "L2 CSAT"
    label: "% L2 w/Csat 1 or 2"
    value_format_name: percent_1
    type: number
    sql: ${count_l2_csat_score_1_or_2}/nullif(${count_l2_csat_responses},0) ;;
    drill_fields: [l2_csat_detail*]
  }

  measure: pct_l2_csat_score_neutral {
    group_label: "L2 CSAT"
    label: "% L2 w/Csat 3"
    value_format_name: percent_1
    type: number
    sql: ${count_l2_csat_score_3}/nullif(${count_l2_csat_responses},0) ;;
    drill_fields: [l2_csat_detail*]
  }

  measure: pct_l2_csat_score_positive {
    group_label: "L2 CSAT"
    label: "% L2 w/Csat 4 or 5"
    value_format_name: percent_1
    type: number
    sql: ${count_l2_csat_score_4_or_5}/nullif(${count_l2_csat_responses},0) ;;
    drill_fields: [l2_csat_detail*]
  }


#}

}
