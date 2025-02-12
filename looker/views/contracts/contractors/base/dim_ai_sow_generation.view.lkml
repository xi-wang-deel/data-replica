view: dim_ai_sow_generation {
  sql_table_name:
   -- if dev -- dev_analytics.contracts.dim_ai_sow_generation
   -- if prod -- analytics.contracts.dim_ai_sow_generation
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:02/11/25;;
## Updated date:02/11/25;;
## Description:'This table holds information on contracts created where the client used AI SOW generation in the contract creation flow. We only surface AI SOW generations which turned into contracts. At the granularity of the AI SOW Generation and contract, so multiple regenerated SOWs can appear here for the same contract.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: scope_generation_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.scope_generation_id ;;
    description: "PK of the table"
    group_label: "IDs"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "FK to contract"
    group_label: "IDs"
  }

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}.hris_profile_id ;;
    description: "Hris profile id belonging to the contract"
    group_label: "IDs"
  }

  dimension: job_title_name {
    type: string
    sql: ${TABLE}.job_title_name ;;
    description: "Job title text at time of creation"
    group_label: "AI SOW Info"
  }

  dimension: seniority_name {
    type: string
    sql: ${TABLE}.seniority_name ;;
    description: "Seniority level text at time of creation"
    group_label: "AI SOW Info"
  }

  dimension: language_code {
    type: string
    sql: ${TABLE}.language_code ;;
    description: "IETF language code"
    group_label: "AI SOW Info"
  }

  dimension: source_type {
    type: string
    sql: ${TABLE}.source_type ;;
    description: "Contract source type (Eg. IC)"
    group_label: "Contract Info"
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract (e.g., Milestone, Fixed)"
    group_label: "Contract Info"
  }

  dimension: result_status {
    type: string
    sql: ${TABLE}.result_status ;;
    description: "Status of the generation"
    group_label: "AI SOW Info"
  }

  dimension: generated_content {
    type: string
    sql: ${TABLE}.generated_content ;;
    description: "AI generated scope content"
    group_label: "AI SOW Info"
  }

  dimension: reaction_type {
    type: string
    sql: ${TABLE}.reaction_type ;;
    description: "User feedback reaction"
    group_label: "AI SOW Info"
  }

  dimension: feedback_comment {
    type: string
    sql: ${TABLE}.feedback_comment ;;
    description: "Optional user feedback comment"
    group_label: "AI SOW Info"
  }

  dimension: generation_type {
    type: string
    sql: ${TABLE}.generation_type ;;
    description: "Indicates the type of the SOW generated per contract. (Initial: first generation from AI, Regeneration: rest of the generations for the same contract.)"
    group_label: "AI SOW Info"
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
    description: "Timestamp when the record is created"
    group_label: "AI SOW Info"
  }

  dimension_group: updated_at {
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
    description: "Timestamp when the record is updated"
    group_label: "AI SOW Info"
  }

#}

}
