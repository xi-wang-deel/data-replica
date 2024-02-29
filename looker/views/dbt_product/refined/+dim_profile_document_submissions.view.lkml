include: "/looker/views/dbt_product/base/dim_profile_document_submissions.view.lkml"
view: +dim_profile_document_submissions {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [profile_id,
             file_id,
             profile_type
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: days_since_profile_creation {
    type: number
    sql: datediff('days', ${profile_created_at_raw}, ${created_at_raw});;
    description: "Number of days to upload since the profile creation date"
  }

  dimension: days_since_request {
    type: number
    sql: datediff('days', ${requested_at_raw}, ${created_at_raw});;
    description: "Number of days to upload since the file requested date"
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: number_profiles {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Profiles that have made an upload"
  }

  measure: number_files {
    type: count_distinct
    sql: ${file_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of uploaded files"
  }

  measure: avg_days_to_upload {
    type: average
    sql: ${days_since_request} ;;
    drill_fields: [detail*]
    description: "Average number of days since profile creation to file submission"
    value_format_name: decimal_1
  }

}
