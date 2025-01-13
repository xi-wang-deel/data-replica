include: "/looker/views/dbt_mobility/base/fact_mobility_process_petitions.view.lkml"
view: +fact_mobility_process_petitions {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [petition_id,
            petition_exhibit_id,
            petition_has_file,
            created_at_date]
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

  measure: number_petitions {
    type: count_distinct
    sql: ${petition_id} ;;
    drill_fields: [detail*]
    description: "Measure for the number of petitions"
  }

  measure: number_exhibit_petitions {
    type: count_distinct
    sql: ${petition_id};;
    filters: [petition_has_exhibit: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of petitions with an exhibit"
  }

  measure: number_exhibits {
    type: count_distinct
    sql: ${petition_exhibit_id} ;;
    drill_fields: [detail*]
    description: "Measure for the number of exhibits"
  }

  measure: number_uploaded_petitions {
    type: count_distinct
    sql: ${petition_id};;
    filters: [petition_has_file: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of petitions with an uploaded file"
  }

  measure: number_manually_uploaded_petitions {
    type: count_distinct
    sql: ${petition_id};;
    filters: [is_manually_uploaded: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of petitions that were uploaded manually"
  }

  measure: number_ai_check_petitions {
    type: count_distinct
    sql: ${petition_id};;
    filters: [finished_ai_check: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of petitions whose ai check were finished"
  }

}
