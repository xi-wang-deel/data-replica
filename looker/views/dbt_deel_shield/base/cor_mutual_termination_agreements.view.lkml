view: cor_mutual_termination_agreements {
  sql_table_name:
   -- if dev -- dev_analytics.shield.cor_mutual_termination_agreements
   -- if prod -- analytics.shield.cor_mutual_termination_agreements
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:01/08/25;;
## Updated date:01/08/25;;
## Description:'This table contains information about Contractor of Record mutual termination agreements. These agreements are necessary when clients try to terminate COR workers earlier than their notice period. The table is at the granularity of each mutual termination agreement, a given contract could have multiple.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: cor_mutual_termination_agreement_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.cor_mutual_termination_agreement_id ;;
    description: "PK of the table"
    group_label: "IDs"
  }

  dimension: public_id {
    type: string
    sql: ${TABLE}.public_id ;;
    description: "Mutual Termination Agreement Public Id"
    group_label: "IDs"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "The contract this mutual termination agreement belongs to"
    group_label: "IDs"
  }

  dimension: proposed_termination_id {
    type: number
    sql: ${TABLE}.proposed_termination_id ;;
    description: "The proposed termination id for the mutual termination agreement"
    group_label: "IDs"
  }

  dimension: honoring_notice_period_termination_id {
    type: number
    sql: ${TABLE}.honoring_notice_period_termination_id ;;
    description: "The fallback termination id will take place in case contractor never engage or reject the mta"
    group_label: "IDs"
  }

  dimension: document_instance_id {
    type: string
    sql: ${TABLE}.document_instance_id ;;
    description: "Document Template instance id (references eor_experience.template_instances)"
    group_label: "IDs"
  }

  dimension: submitted_by_profile_id {
    type: number
    sql: ${TABLE}.submitted_by_profile_id ;;
    description: "The profile id of the user who created the mutual termination agreement"
    group_label: "IDs"
  }

  dimension: worker_profile_id {
    type: number
    sql: ${TABLE}.worker_profile_id ;;
    description: "The profile id of worker"
    group_label: "IDs"
  }

  dimension: client_profile_id {
    type: number
    sql: ${TABLE}.client_profile_id ;;
    description: "The profile id of client"
    group_label: "IDs"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "The status of the Mutual Termination Agreement"
    group_label: "MTA Info"
  }

  dimension: document_file_path {
    type: string
    sql: ${TABLE}.document_file_path ;;
    description: "S3 path to the document"
    group_label: "MTA Info"
  }

  dimension: worker_signature_status {
    type: string
    sql: ${TABLE}.worker_signature_status ;;
    description: "The status worker signature"
    group_label: "MTA Info"
  }

  dimension: client_signature_status {
    type: string
    sql: ${TABLE}.client_signature_status ;;
    description: "The status client signature"
    group_label: "MTA Info"
  }

  dimension: additional_comment {
    type: string
    sql: ${TABLE}.additional_comment ;;
    description: "Additional comment from worker when rejecting"
    group_label: "MTA Info"
  }

  dimension_group: proposed {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.proposed_date ;;
    description: "The proposed date by the mutual termination agreement"
    group_label: "MTA Dates"
  }

  dimension_group: honoring_notice_period {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.honoring_notice_period_date ;;
    description: "The fallback date in case contractor never engage or reject the MTA"
    group_label: "MTA Dates"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Creation date of the Mutual termination agreement"
    group_label: "MTA Dates"
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Date when the Mutual termination agreement was updated"
    group_label: "MTA Dates"
  }

  dimension_group: applied_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.applied_at ;;
    description: "The date when the mutual termination is applied"
    group_label: "MTA Dates"
  }

#}

}
