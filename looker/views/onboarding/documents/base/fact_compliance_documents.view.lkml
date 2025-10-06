view: fact_compliance_documents {
  sql_table_name:
    -- if dev -- dev_analytics.onboarding.fact_compliance_documents
    -- if prod -- analytics.onboarding.fact_compliance_documents
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'CHARLES_VERRELL' ;;
## Created date:10/24/23;;
## Updated date:10/24/23;;
## Description:'Data Owner: Elijah Evans, Analytics Engineering\nSlack Channel ID: C053J8H89K2\n\nDev Owner: N/A\n\nAnalytics model for tracking requirements and submissions of compliance documents on the Deel platform\n';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      title,
      country
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: file_id {
    type: string
    hidden: yes
    sql: ${TABLE}.file_id ;;
    description: "ID of the compliance document PK"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Type of worker uploading compliance document"
  }

  dimension: requirement_id {
    type: number
    hidden: yes
    sql: ${TABLE}.requirement_id ;;
    description: "ID of the compliance docs requirement that needs to be fufilled by employee"
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}.contract_id ;;
    description: "ID of contract connected to compliance file"
  }

  dimension: is_shielded {
    type: yesno
    sql: ${TABLE}.is_shielded ;;
    description: "Boolean flag to identify if contract is shielded"
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract connected to compliance file"
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: "Main type of contract connected to compliance file"
  }

  dimension: contract_type_group {
    type: string
    sql: ${TABLE}.contract_type_group ;;
    description: "Group type of contract connected to compliance file"
  }

  dimension: contractor_profile_id {
    type: number
    sql: ${TABLE}.contractor_profile_id ;;
    description: "ID of the profile of the employee"
  }

  dimension_group: file_created_at {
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
    description: "Timestamp of when the file was uploaded/delivered by the employee"
  }

  dimension_group: file_updated_at {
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
    sql: ${TABLE}.file_updated_at ;;
    description: "Timestamp of when the file was updated by the employee"
  }

  dimension_group: file_approved_at {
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
    sql: ${TABLE}.file_approved_at ;;
    description: "Timestamp of when the file was approved"
  }

  dimension_group: file_first_rejected_at {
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
    sql: ${TABLE}.file_first_rejected_at ;;
    description: "Timestamp of when the file was rejected"
  }

  dimension: hours_to_first_review {
    type: number
    label: "Hours to First Review (Approval or Rejection)"
    sql:
    datediff(
      hour,
      ${file_created_at_raw},
      coalesce(${file_approved_at_raw}, ${file_first_rejected_at_raw})
    ) ;;
    description: "Time in hours from file submission to first review action, either approval or rejection."
  }

  dimension: title {
    type: string
    sql: ${TABLE}.title ;;
    description: "Name of the document being uploaded/delivered by the employee"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "Description of the document being uploaded/delivered by the employee"
  }

  dimension: is_optional {
    type: yesno
    sql: ${TABLE}.is_optional ;;
    description: "Flag to whether it's optional to upload/deliver the compliance document"
  }

  dimension: deel_fillable {
    type: yesno
    sql: ${TABLE}.deel_fillable ;;
    description: "Flag to whether the document is able to be filled on platform"
  }

  dimension: deel_fillable_test_mode_enabled {
    type: yesno
    sql: ${TABLE}.deel_fillable_test_mode_enabled ;;
    description: "Flag to whether we are testing the ability of document to be filled on platform"
  }

  dimension: can_submit_on_platform {
    type: yesno
    sql: ${TABLE}.can_submit_on_platform ;;
    description: "Flag condition taking into account when the fillable document was created to determine whether the document can actually be submitted on platform"
  }

  dimension: is_submitted_on_platform {
    type: yesno
    sql: ${TABLE}.is_submitted_on_platform ;;
    description: "Flag to whether document was submitted on platform"
  }

  dimension: state {
    type: string
    sql: ${TABLE}.state ;;
    description: "US state where compliance document is required"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Country where compliance document is required"
  }

  dimension: first_rejection_reason {
    type: string
    sql: ${TABLE}.first_rejection_reason ;;
    description: "First rejection reason from rejection logs"
  }

  dimension: first_rejection_reason_message {
    type: string
    sql: ${TABLE}.first_rejection_reason_message ;;
    description: "First detailed rejection reason from rejection logs"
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

  measure: count_submitted {
    type: count_distinct
    sql: ${file_id} ;;
    drill_fields: [detail*]
  }

  measure: count_submitted_on_platform {
    type: count_distinct
    sql: ${file_id} ;;
    filters: [is_submitted_on_platform: "TRUE"]
    drill_fields: [detail*]
  }

  measure: count_rejected {
    type: count_distinct
    sql: ${file_id} ;;
    filters: [first_rejection_reason: "-NULL"]
    drill_fields: [detail*]
  }

#}

}
