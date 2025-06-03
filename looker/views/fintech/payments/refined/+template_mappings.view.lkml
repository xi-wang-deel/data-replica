include: "../base/template_mappings.view.lkml"
view: +template_mappings {


##################
#---VIEW ADMIN---#
##################

## Owner:'Vishal Gandhi' ;;
## Created date: 2025-05-22 ;;
## Updated date: 2025-06-03 ;;
## Description: 'This view contains information about template mappings and whether the GP entities have a bank file template mapping request created and their status' ;;


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

#}

##################
#--- MEASURES ---#
##################

#{
  measure: count_templates {
    type: count_distinct
    sql:  ${template_id} ;;
    description: "Distinct count of template_id"
  }

  measure: count_template_mappings {
    type: count_distinct
    sql:  ${template_mapping_id} ;;
    description: "Distinct count of template_mapping_id (or unique requests for creation of bank files)"
  }

  measure: count_completed_templates {
    type: count_distinct
    sql:  ${template_id} ;;
    filters: [status: "COMPLETED"]
    description: "Count of completed templates"
  }

  measure: count_completed_template_mappings {
    type: count_distinct
    sql:  ${template_mapping_id} ;;
    filters: [status: "COMPLETED"]
    description: "Count of completed template_mapping_id"
  }

  measure: count_archived_templates {
    type: count_distinct
    sql:  ${template_id} ;;
    filters: [status: "ARCHIVED"]
    description: "Count of archived templates"
  }

  measure: count_archived_template_mappings {
    type: count_distinct
    sql:  ${template_mapping_id} ;;
    filters: [status: "ARCHIVED"]
    description: "Count of archived template_mapping_id"
  }

  measure: count_pending_templates {
    type: count_distinct
    sql:  ${template_id} ;;
    filters: [status: "PENDING"]
    description: "Count of pending templates"
  }

  measure: count_pending_template_mappings {
    type: count_distinct
    sql:  ${template_mapping_id} ;;
    filters: [status: "PENDING"]
    description: "Count of pending template_mapping_id"
  }

  measure: count_templates_in_review {
    type: count_distinct
    sql:  ${template_id} ;;
    filters: [status: "IN_REVIEW"]
    description: "Count of in review templates"
  }

  measure: count_template_mappings_in_review {
    type: count_distinct
    sql:  ${template_mapping_id} ;;
    filters: [status: "IN_REVIEW"]
    description: "Count of in review template_mapping_id"
  }

  measure: first_creation_date {
    sql:  min(${created_at_date}) ;;
    description: "First creation date"
  }

  measure: avg_time_to_completion_days {
    type: number
    sql: AVG(CASE
             WHEN ${status} = 'COMPLETED'
               AND ${created_at_raw} IS NOT NULL
               AND ${updated_at_raw} IS NOT NULL
             THEN DATEDIFF('day', ${created_at_raw}, ${updated_at_raw})
           END) ;;
    value_format_name: decimal_3
    description: "Average time in days from creation to completion (only for status = COMPLETED)"
  }

#}

############################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
############################################

#{
#}

}
