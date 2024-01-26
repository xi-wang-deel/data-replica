view: dim_profile_document_submissions {
  sql_table_name: dbt_product.dim_profile_document_submissions ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:01/23/24;;
## Updated date:01/23/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [profile_id,
             file_id
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: profile_document_submissions_id {
    type: string
    sql: ${TABLE}.profile_document_submissions_id ;;
    primary_key: yes
    description: "Unique key for the profile document submissions"
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
    description: "User profile identifier of any profile type associated with the document submission."
  }

  dimension: file_id {
    type: number
    sql: ${TABLE}.file_id ;;
    description: "Primary Key - Unique identifier for the file submission"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp indicating when this entry in the document submissions table was created"
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    description: "Type of profile associated with the document submission"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
