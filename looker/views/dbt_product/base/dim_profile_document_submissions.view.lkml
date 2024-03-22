view: dim_profile_document_submissions {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.dim_profile_document_submissions
    -- if prod -- analytics.dbt_product.dim_profile_document_submissions
    ;;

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

  dimension: file_type {
    type: number
    sql: ${TABLE}.file_type ;;
    description: "If we requested document is compliance or custom"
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
    sql: ${TABLE}.file_created_at ;;
    description: "Timestamp indicating when this entry in the document submissions table was created"
  }

  dimension_group: requested_at {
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
    sql: ${TABLE}.requested_at ;;
    description: "Timestamp indicating when the document was requested"
  }

  dimension_group: profile_created_at {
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
    sql: ${TABLE}.profile_created_at ;;
    description: "Timestamp indicating when the profile was created"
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
