view: dim_candidates {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_extra.dim_candidates
   -- if prod -- analytics.dbt_deel_extra.dim_candidates
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:08/23/24;;
## Updated date:08/23/24;;
## Description:'This view contains data on candidates for the VMS product';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: candidate_id {
    primary_key: yes
    group_label: "IDs"
    type: number
    sql: ${TABLE}.candidate_id ;;
    description: "PK of the table"
  }

  dimension: public_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.public_id ;;
    description: "System public id"
  }

  dimension: talent_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.talent_id ;;
    description: "Reference to the Talents entity"
  }

  dimension: vendor_requisition_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.vendor_requisition_id ;;
    description: "Reference to the vendor_requisitions entity"
  }

  dimension: approval_request_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.approval_request_id ;;
    description: "Reference to the ApprovalRequests entity"
  }

  dimension: contract_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Reference to the Contract entity"
  }

  dimension: created_by_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.created_by_id ;;
    description: "Reference to the Profile entity"
  }

  dimension: updated_by_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.updated_by_id ;;
    description: "Reference to the Profile entity"
  }

  dimension: first_name {
    group_label: "Candidate data"
    type: string
    sql: ${TABLE}.first_name ;;
    description: "The displayable first name of candidate"
    required_access_grants: [can_access_pii_data]
  }

  dimension: last_name {
    group_label: "Candidate data"
    type: string
    sql: ${TABLE}.last_name ;;
    description: "The displayable last name of candidate"
    required_access_grants: [can_access_pii_data]
  }

  dimension: email {
    group_label: "Candidate data"
    type: string
    sql: ${TABLE}.email ;;
    description: "Candidate email address"
    required_access_grants: [can_access_pii_data]
  }

  dimension: job_title {
    group_label: "Candidate data"
    type: string
    sql: ${TABLE}.job_title ;;
    description: "The displayable job title of candidate"
  }

  dimension: candidate_status {
    group_label: "Candidate data"
    type: string
    sql: ${TABLE}.candidate_status ;;
    description: "Candidate status"
  }

  dimension: residence_country {
    group_label: "Candidate data"
    type: string
    sql: ${TABLE}.residence_country ;;
    description: "Reference to the Country entity"
  }

  dimension: open_to_work_countries {
    group_label: "Candidate data"
    type: string
    sql: ${TABLE}.open_to_work_countries ;;
    description: "List of countries candidate open to work"
  }

  dimension: right_to_work_countries {
    group_label: "Candidate data"
    type: string
    sql: ${TABLE}.right_to_work_countries ;;
    description: "List of countries candidate has right to work"
  }

  dimension: avatar_url {
    group_label: "Candidate data"
    type: string
    sql: ${TABLE}.avatar_url ;;
    description: "Candidate avatar url"
  }

  dimension: linkedin_url {
    group_label: "Candidate data"
    type: string
    sql: ${TABLE}.linkedin_url ;;
    description: "Candidate linkedin url"
    required_access_grants: [can_access_pii_data]
  }

  dimension: portfolio_url {
    group_label: "Candidate data"
    type: string
    sql: ${TABLE}.portfolio_url ;;
    description: "Candidate portfolio url"
    required_access_grants: [can_access_pii_data]
  }

  dimension: note {
    group_label: "Candidate data"
    type: string
    sql: ${TABLE}.note ;;
    description: "Notes about Candidate"
    required_access_grants: [can_access_pii_data]
  }

  dimension: currency {
    group_label: "Candidate data"
    type: string
    sql: ${TABLE}.currency ;;
    description: "Rate currency of candidate salary range"
  }

  dimension: rate_scale {
    group_label: "Candidate data"
    type: string
    sql: ${TABLE}.rate_scale ;;
    description: "Rate scale of candidate salary range"
  }

  dimension: rate {
    group_label: "Candidate data"
    type: string
    sql: ${TABLE}.rate ;;
    description: "Rate of candidate salary"
  }

  dimension: yoe {
    group_label: "Candidate data"
    type: number
    sql: ${TABLE}.yoe ;;
    description: "Candidate year of experience"
  }

  dimension_group: rejected_at {
    group_label: "Candidate dates"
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
    sql: ${TABLE}.rejected_at ;;
    description: "Date when candidate was rejected by the client"
  }

  dimension_group: approved_at {
    group_label: "Candidate dates"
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
    sql: ${TABLE}.approved_at ;;
    description: "Date when candidate was approved by the client"
  }

  dimension_group: candidate_offer_approved_at {
    group_label: "Candidate dates"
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
    sql: ${TABLE}.candidate_offer_approved_at ;;
    description: "Date when candidate offer was approved by the vendor (this happens after the client approves the candidate and creates an offer)"
  }

  dimension_group: candidate_offer_rejected_at {
    group_label: "Candidate dates"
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
    sql: ${TABLE}.candidate_offer_rejected_at ;;
    description: "Date when candidate offer was rejected by the vendor (this happens after the client approves the candidate and creates an offer)"
  }

  dimension_group: candidate_approved_by_both_parties_at {
    group_label: "Candidate dates"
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
    sql: ${TABLE}.candidate_approved_by_both_parties_at ;;
    description: "Returns true if the candidate is both approved by the client and the vendor."
  }

  dimension_group: status_updated_at {
    group_label: "Candidate dates"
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
    sql: ${TABLE}.status_updated_at ;;
    description: "Date when status was updated"
  }

  dimension_group: created_at {
    group_label: "Candidate dates"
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
    description: "Timestamp when the record was created"
  }

  dimension_group: updated_at {
    group_label: "Candidate dates"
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
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when the record was updated"
  }

#}

}
