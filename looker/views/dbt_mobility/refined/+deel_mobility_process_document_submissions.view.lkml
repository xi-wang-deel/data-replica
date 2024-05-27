include: "/looker/views/dbt_mobility/base/deel_mobility_process_document_submissions.view.lkml"
view: +deel_mobility_process_document_submissions {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: []
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{


#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: number_accepted_submissions {
    type: count_distinct
    sql: case when ${status} = 'APPROVED' then ${process_document_submission_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of submissions that have been accepted"
  }

  measure: number_rejected_submissions {
    type: count_distinct
    sql: case when ${status} = 'REJECTED' then ${process_document_submission_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of submissions that have been rejected"
  }

  measure: rejection_rate {
    sql: div0(${number_rejected_submissions} , ${count}) ;;
    drill_fields: [detail*]
    value_format_name: percent_0
    description: "Percentage of submissions that have been rejected"
  }



}
