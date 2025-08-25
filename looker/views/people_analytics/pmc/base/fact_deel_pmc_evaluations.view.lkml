view: fact_deel_pmc_evaluations {
  sql_table_name:
   -- if dev -- dev_people_analytics.marts.fact_deel_pmc_evaluations
   -- if prod -- people_analytics.marts.fact_deel_pmc_evaluations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUCAS_MANZATTO' ;;
## Created date:08/22/25;;
## Updated date:08/22/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Primary Key"
    primary_key: yes
    }

  dimension: review_cycle_id {
    type: string
    sql: ${TABLE}.review_cycle_id ;;
    description: "Review Cycle ID"
  }

  dimension: review_cycle_title {
    type: string
    sql: ${TABLE}.review_cycle_title ;;
    description: "Title of the review cycle"
  }

  dimension: worker_id {
    type: number
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the hris profile"
  }

  dimension: reviewee_id {
    type: string
    sql: ${TABLE}.reviewee_id ;;
    description: "The reviewee hris user id"
  }

  dimension: self_above_and_beyond {
    type: number
    sql: ${TABLE}.self_above_and_beyond ;;
    description: "Average self-evaluation score for I successfully delivered work outcomes over and above my scope of work."
    group_label: "Self"
  }

  dimension: self_accountable {
    type: number
    sql: ${TABLE}.self_accountable ;;
    description: "Average self-evaluation score for I successfully delivered the work I am accountable for."
    group_label: "Self"
  }

  dimension: self_choose_deel {
    type: number
    sql: ${TABLE}.self_choose_deel ;;
    description: "Average self-evaluation score for I would choose to join Deel today in my current role."
    group_label: "Self"
  }

  dimension: self_competency {
    type: number
    sql: ${TABLE}.self_competency ;;
    description: "Average self-evaluation score for I have reached a level of competency in my role to effectively develop others using my skills and experience."
    group_label: "Self"
  }

  dimension: self_integrity {
    type: number
    sql: ${TABLE}.self_integrity ;;
    description: "Average self-evaluation score for I act with integrity and genuine care when working and communicating with customers and teammates."
    group_label: "Self"
  }

  dimension: self_managed_workload {
    type: number
    sql: ${TABLE}.self_managed_workload ;;
    description: "Average self-evaluation score for I effectively managed my workload and set appropriate expectations on delivery of my work."
    group_label: "Self"
  }

  dimension: self_positive_impact {
    type: number
    sql: ${TABLE}.self_positive_impact ;;
    description: "Average self-evaluation score for I made a positive impact at Deel (among my peers, in my team, on our product, with our customers)."
    group_label: "Self"
  }

  dimension: self_positivity {
    type: number
    sql: ${TABLE}.self_positivity ;;
    description: "Average self-evaluation score for I approach work with a balanced perspective and maintain positivity about my work."
    group_label: "Self"
  }

  dimension: self_speed {
    type: number
    sql: ${TABLE}.self_speed ;;
    description: "Average self-evaluation score for I do not wait for tomorrow to do what could be done today and work at speed to deliver results for our customers and teammates."
    group_label: "Self"
  }

  dimension: upward_action_oriented {
    type: number
    sql: ${TABLE}.upward_action_oriented ;;
    description: "Average upward feedback score for My manager is action-oriented and effectively drives results."
    group_label: "Upward"
  }

  dimension: upward_actionable_feedback {
    type: number
    sql: ${TABLE}.upward_actionable_feedback ;;
    description: "Average upward feedback score for My manager provides me regular, actionable feedback to help me improve."
    group_label: "Upward"
  }

  dimension: upward_choose_this_person {
    type: number
    sql: ${TABLE}.upward_choose_this_person ;;
    description: "Average upward feedback score for I would choose this person to be my manager today."
    group_label: "Upward"
  }

  dimension: upward_communicator {
    type: number
    sql: ${TABLE}.upward_communicator ;;
    description: "Average upward feedback score for My manager is a good communicator and shares relevant information clearly and in a timely manner."
    group_label: "Upward"
  }

  dimension: upward_integrity {
    type: number
    sql: ${TABLE}.upward_integrity ;;
    description: "Average upward feedback score for My manager acts with integrity and genuine care when working and communicating with customers and teammates."
    group_label: "Upward"
  }

  dimension: upward_listens_to_feedback {
    type: number
    sql: ${TABLE}.upward_listens_to_feedback ;;
    description: "Average upward feedback score for My manager listens to feedback and takes appropriate action."
    group_label: "Upward"
  }

  dimension: upward_positive_impact {
    type: number
    sql: ${TABLE}.upward_positive_impact ;;
    description: "Average upward feedback score for My manager made a positive impact at Deel (amongst their peers, in our team, on our product, with our customers)."
    group_label: "Upward"
  }

  dimension: upward_positivity {
    type: number
    sql: ${TABLE}.upward_positivity ;;
    description: "Average upward feedback score for My manager approaches work with a balanced perspective and maintains positivity about their work."
    group_label: "Upward"
  }

  dimension: upward_speed {
    type: number
    sql: ${TABLE}.upward_speed ;;
    description: "Average upward feedback score for My manager does not wait for tomorrow to do what could be done today and works at speed to deliver results for our customers and teammates."
    group_label: "Upward"
  }

  dimension: downward_above_and_beyond {
    type: number
    sql: ${TABLE}.downward_above_and_beyond ;;
    description: "Average downward feedback score for This person successfully delivered work over and above their role and scope of work. and The team member successfully delivered work over and above their role and scope of work."
    group_label: "Downward"
  }

  dimension: downward_accountable {
    type: number
    sql: ${TABLE}.downward_accountable ;;
    description: "Average downward feedback score for This person successfully delivered the work they are accountable for (this may include, but is not limited to, assigned individual, team or department OKRs)."
    group_label: "Downward"
  }

  dimension: downward_choose_deel {
    type: number
    sql: ${TABLE}.downward_choose_deel ;;
    description: "Average downward feedback score for I would choose this person to join my team today."
    group_label: "Downward"
  }

  dimension: downward_competency {
    type: number
    sql: ${TABLE}.downward_competency ;;
    description: "Average downward feedback score for This person has reached a level of competency in their role to effectively develop others using their skills and experience."
    group_label: "Downward"
  }

  dimension: downward_integrity {
    type: number
    sql: ${TABLE}.downward_integrity ;;
    description: "Average downward feedback score for This person acts with integrity and genuine care when working and communicating with customers and teammates."
    group_label: "Downward"
  }

  dimension: downward_managed_workload {
    type: number
    sql: ${TABLE}.downward_managed_workload ;;
    description: "Average downward feedback score for This person effectively managed their workload (this may include setting appropriate expectations for delivery of work)."
    group_label: "Downward"
  }

  dimension: downward_positive_impact {
    type: number
    sql: ${TABLE}.downward_positive_impact ;;
    description: "Average downward feedback score for This person made a positive impact at Deel (among their peers, in their team, on our product, with our customers)."
    group_label: "Downward"
  }

  dimension: downward_positivity {
    type: number
    sql: ${TABLE}.downward_positivity ;;
    description: "Average downward feedback score for This person approaches work with a balanced perspective and maintains positivity about their work."
    group_label: "Downward"
  }

  dimension: downward_speed {
    type: number
    sql: ${TABLE}.downward_speed ;;
    description: "Average downward feedback score for This person does not wait for tomorrow to do what could be done today and works at speed to deliver results for our customers and teammates."
    group_label: "Downward"
  }

  dimension: downward_overall_performance {
    type: number
    sql: ${TABLE}.downward_overall_performance ;;
    description: "Average downward feedback score for How would you rate the team member's overall performance?"
    group_label: "Downward"
  }

  dimension: downward_award {
    type: number
    sql: ${TABLE}.downward_award ;;
    description: "Average downward feedback score for I would significantly award this person for their performance contributions compared to their peers."
    group_label: "Downward"
  }

  dimension: calibrated_score {
    type: number
    sql: ${TABLE}.calibrated_score ;;
    description: "Calibrated score for the worker."
    group_label: "Calibration"
  }

  dimension: avg_self {
    type: number
    sql: ${TABLE}.avg_self ;;
    description: "Average feedback score for all self questions."
    group_label: "Overall"
  }

  dimension: avg_upward {
    type: number
    sql: ${TABLE}.avg_upward ;;
    description: "Average feedback score for all upward questions."
    group_label: "Overall"
  }

  dimension: avg_downward {
    type: number
    sql: ${TABLE}.avg_downward ;;
    description: "Average feedback score for all downward questions."
    group_label: "Overall"
  }


#}

##################
#---MEASURES---#
##################

# --- Self Measures ---
# Average of self scores across workers
  measure: average_self {
    type: average
    sql: ${avg_self} ;;
    description: "Overall average of self-evaluation scores across workers"
    group_label: "Overall"
  }

# Average of upward scores across workers
  measure: average_upward {
    type: average
    sql: ${avg_upward} ;;
    description: "Overall average of upward feedback scores across workers"
    group_label: "Overall"
  }

# Average of downward scores across workers
  measure: average_downward {
    type: average
    sql: ${avg_downward} ;;
    description: "Overall average of downward feedback scores across workers"
    group_label: "Overall"
  }
  measure: avg_self_above_and_beyond {
    type: average
    sql: ${self_above_and_beyond} ;;
    description: "Average score for self_above_and_beyond question"
    group_label: "Self"
  }

  measure: avg_self_accountable {
    type: average
    sql: ${self_accountable} ;;
    description: "Average score for self_accountable question"
    group_label: "Self"
  }

  measure: avg_self_choose_deel {
    type: average
    sql: ${self_choose_deel} ;;
    description: "Average score for self_choose_deel question"
    group_label: "Self"
  }

  measure: avg_self_competency {
    type: average
    sql: ${self_competency} ;;
    description: "Average score for self_competency question"
    group_label: "Self"
  }

  measure: avg_self_integrity {
    type: average
    sql: ${self_integrity} ;;
    description: "Average score for self_integrity question"
    group_label: "Self"
  }

  measure: avg_self_managed_workload {
    type: average
    sql: ${self_managed_workload} ;;
    description: "Average score for self_managed_workload question"
    group_label: "Self"
  }

  measure: avg_self_positive_impact {
    type: average
    sql: ${self_positive_impact} ;;
    description: "Average score for self_positive_impact question"
    group_label: "Self"
  }

  measure: avg_self_positivity {
    type: average
    sql: ${self_positivity} ;;
    description: "Average score for self_positivity question"
    group_label: "Self"
  }

  measure: avg_self_speed {
    type: average
    sql: ${self_speed} ;;
    description: "Average score for self_speed question"
    group_label: "Self"
  }

# --- Upward Measures ---
  measure: avg_upward_action_oriented {
    type: average
    sql: ${upward_action_oriented} ;;
    description: "Average score for upward_action_oriented question"
    group_label: "Upward"
  }

  measure: avg_upward_actionable_feedback {
    type: average
    sql: ${upward_actionable_feedback} ;;
    description: "Average score for upward_actionable_feedback question"
    group_label: "Upward"
  }

  measure: avg_upward_choose_this_person {
    type: average
    sql: ${upward_choose_this_person} ;;
    description: "Average score for upward_choose_this_person question"
    group_label: "Upward"
  }

  measure: avg_upward_communicator {
    type: average
    sql: ${upward_communicator} ;;
    description: "Average score for upward_communicator question"
    group_label: "Upward"
  }

  measure: avg_upward_integrity {
    type: average
    sql: ${upward_integrity} ;;
    description: "Average score for upward_integrity question"
    group_label: "Upward"
  }

  measure: avg_upward_listens_to_feedback {
    type: average
    sql: ${upward_listens_to_feedback} ;;
    description: "Average score for upward_listens_to_feedback question"
    group_label: "Upward"
  }

  measure: avg_upward_positive_impact {
    type: average
    sql: ${upward_positive_impact} ;;
    description: "Average score for upward_positive_impact question"
    group_label: "Upward"
  }

  measure: avg_upward_positivity {
    type: average
    sql: ${upward_positivity} ;;
    description: "Average score for upward_positivity question"
    group_label: "Upward"
  }

  measure: avg_upward_speed {
    type: average
    sql: ${upward_speed} ;;
    description: "Average score for upward_speed question"
    group_label: "Upward"
  }

# --- Downward Measures ---
  measure: avg_downward_above_and_beyond {
    type: average
    sql: ${downward_above_and_beyond} ;;
    description: "Average score for downward_above_and_beyond question"
    group_label: "Downward"
  }

  measure: avg_downward_accountable {
    type: average
    sql: ${downward_accountable} ;;
    description: "Average score for downward_accountable question"
    group_label: "Downward"
  }

  measure: avg_downward_choose_deel {
    type: average
    sql: ${downward_choose_deel} ;;
    description: "Average score for downward_choose_deel question"
    group_label: "Downward"
  }

  measure: avg_downward_competency {
    type: average
    sql: ${downward_competency} ;;
    description: "Average score for downward_competency question"
    group_label: "Downward"
  }

  measure: avg_downward_integrity {
    type: average
    sql: ${downward_integrity} ;;
    description: "Average score for downward_integrity question"
    group_label: "Downward"
  }

  measure: avg_downward_managed_workload {
    type: average
    sql: ${downward_managed_workload} ;;
    description: "Average score for downward_managed_workload question"
    group_label: "Downward"
  }

  measure: avg_downward_positive_impact {
    type: average
    sql: ${downward_positive_impact} ;;
    description: "Average score for downward_positive_impact question"
    group_label: "Downward"
  }

  measure: avg_downward_positivity {
    type: average
    sql: ${downward_positivity} ;;
    description: "Average score for downward_positivity question"
    group_label: "Downward"
  }

  measure: avg_downward_speed {
    type: average
    sql: ${downward_speed} ;;
    description: "Average score for downward_speed question"
    group_label: "Downward"
  }

  measure: avg_downward_overall_performance {
    type: average
    sql: ${downward_overall_performance} ;;
    description: "Average score for downward_overall_performance question"
    group_label: "Downward"
  }

  measure: avg_downward_award {
    type: average
    sql: ${downward_award} ;;
    description: "Average score for downward_award question"
    group_label: "Downward"
  }

  measure: avg_calibrated_score {
    type: average
    sql: ${calibrated_score} ;;
    description: "Average score for calibrated_score"
    group_label: "Calibration"
  }

}
