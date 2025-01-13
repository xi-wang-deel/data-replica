include: "/looker/views/dbt_mobility/base/fact_mobility_process_form_requirements_submissions.view.lkml"
view: +fact_mobility_process_form_requirements_submissions {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [process_id,
            form_id,
            form_submission_id,
            has_form_submission]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

dimension: days_to_submission {
  type: number
  sql: datediff('day', ${required_at_raw}, ${submitted_at_raw}) ;;
  description: "Number of days it took from requirement to submission"
}

dimension: is_submission_completed {
  type: yesno
  sql: ${submission_status} = 'SUBMITTED' ;;
  description: "Is the submission status submitted"
}
#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: number_requirements {
    type: count_distinct
    sql: ${unique_key};;
    drill_fields: [detail*]
    description: "Measure for the number of requirements"
  }

  measure: number_submitted_requirements {
    type: count_distinct
    sql: ${unique_key};;
    filters: [has_form_submission: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of requirements with a submission"
  }

  measure: number_completed_requirements {
    type: count_distinct
    sql: ${unique_key};;
    filters: [is_submission_completed: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of requirements with a completed submission"
  }

  measure: number_submissions {
    type: count_distinct
    sql: ${form_submission_id};;
    drill_fields: [detail*]
    description: "Measure for the number of submissions"
  }

  measure: average_days_to_submission {
    type: average
    sql: ${average_days_to_submission};;
    drill_fields: [detail*]
    description: "Average number of days it takes to submit a requiremed form"
  }

}
