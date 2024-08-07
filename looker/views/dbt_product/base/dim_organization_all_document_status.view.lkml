view: dim_organization_all_document_status {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_product.dim_organization_all_document_status
   -- if prod -- analytics.dbt_product.dim_organization_all_document_status
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:05/22/24;;
## Updated date:05/22/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [

    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: id {
    primary_key: yes
    sql: concat(${TABLE}.legal_entity_id, ${TABLE}.document_name,  ${TABLE}.requested_at );;
  }

  dimension: document_name {
    type: string
    sql: ${TABLE}.document_name ;;
    description: "Name of the Requested Document"
  }

  dimension: document_compliance_status {
    type: string
    sql: ${TABLE}.document_compliance_status ;;
    description: "Status of the submission"
  }

  dimension: time_to_be_submitted {
    type: string
    sql: ${TABLE}.time_to_be_submitted ;;
    description: "When is the client supposed to submit the document"
  }

  #dimension_group: requested_at {
    #type: time
    #timeframes: [
      #raw,
      #time,
      #date,
      #week,
      #month,
      #quarter,
      #year
    #]
    #sql: ${TABLE}.requested_at ;;
    #description: "Time of Document request"
  #}

  dimension_group: submitted_at {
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
    sql: ${TABLE}.submitted_at ;;
    description: "Time of Document Submission"
  }

  dimension_group: reviewed_at{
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
    sql: ${TABLE}.reviewed_at;;
    description: "Time of Document Reviewed"
  }

  dimension_group: approved_at {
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
    sql: case when ${document_compliance_status} = 'APPROVED' then ${reviewed_at_raw}  else null end;;
    description: "Time of Document Approved"
  }

  dimension_group: rejected_at {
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
    sql: case when ${document_compliance_status} = 'REJECTED' then ${reviewed_at_raw}  else null end;;
    description: "Time of Document Rejected"
  }

  dimension_group: entity_created_at {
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
    sql: ${TABLE}.entity_created_at ;;
    description: "Time of Entity Creation"
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    description: "Unique ID of the Entity"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Name of the Entity"
  }

  dimension: legal_entity_country {
    type: string
    sql: ${TABLE}.legal_entity_country ;;
    description: "Country of the Entity"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Unique ID of the Organization"
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "Name of the Organization"
  }

  dimension: is_approval_required {
    type: yesno
    sql: ${TABLE}.is_approval_required ;;
    description: "Does the document need to be approved?"
  }

  dimension: is_submission_required {
    type: yesno
    sql: ${TABLE}.is_submission_required ;;
    description: "Does the document need to be submitted?"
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

  measure: time_to_submission {
    type: median
    sql: datediff('d', ${entity_created_at_raw}, ${submitted_at_date}) ;;
    description: "Median number of days between entity created and submition the document"
  }

  measure: time_to_review {
    type: median
    sql: datediff('d', ${entity_created_at_raw}, ${reviewed_at_date}) ;;
    description: "Median number of days between entity created and review the document"
  }

  measure: time_to_approval {
    type: median
    sql: datediff('d', ${entity_created_at_raw}, ${approved_at_date}) ;;
    description: "Median number of days between entity created and approval the document"
  }

  measure: time_to_submission_for_entity {
    type: max
    sql: datediff('d', ${entity_created_at_raw}, ${approved_at_date}) ;;
    description: "Time between entity created and last document submission"
  }

  measure: time_to_review_for_entity {
    type: max
    sql: datediff('d', ${entity_created_at_raw}, ${reviewed_at_date}) ;;
    description: "Time between entity created and last document review"
  }

  measure: time_to_approval_for_entity {
    type: max
    sql: datediff('d', ${entity_created_at_raw}, ${approved_at_date}) ;;
    description: "Time between entity created and last document approval"
  }

#}

}
