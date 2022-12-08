view: shield_msas {
  sql_table_name: "DBT_DEEL_SHIELD"."SHIELD_MSAS"
    ;;

  dimension: contract_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: additional_fee {
    type: number
    sql: ${TABLE}."ADDITIONAL_FEE" ;;
  }

  dimension: admin_dash_link {
    type: string
    sql: ${TABLE}."ADMIN_DASH_LINK" ;;
  }

  dimension: attachment {
    type: string
    sql: ${TABLE}."ATTACHMENT" ;;
  }

  dimension: client_legal_entity_id {
    type: number
    sql: ${TABLE}."CLIENT_LEGAL_ENTITY_ID" ;;
  }

  dimension_group: client_signed {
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
    sql: ${TABLE}."CLIENT_SIGNED_AT" ;;
  }

  dimension_group: completed {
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
    sql: ${TABLE}."COMPLETED_AT" ;;
  }

  dimension_group: completion {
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
    sql: ${TABLE}."COMPLETION_DATE" ;;
  }

  dimension: consulting_fee {
    type: number
    sql: ${TABLE}."CONSULTING_FEE" ;;
  }


  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: deleted_reason {
    type: string
    sql: ${TABLE}."DELETED_REASON" ;;
  }

  dimension: deposit_fee {
    type: number
    sql: ${TABLE}."DEPOSIT_FEE" ;;
  }

  dimension: deposit_fee_type {
    type: string
    sql: ${TABLE}."DEPOSIT_FEE_TYPE" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: document_file_id {
    type: number
    sql: ${TABLE}."DOCUMENT_FILE_ID" ;;
  }

  dimension_group: effective_date {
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
    sql: ${TABLE}.CAST(${TABLE}."EFFECTIVE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: initial_term {
    type: string
    sql: ${TABLE}."INITIAL_TERM" ;;
  }

  dimension: interest_rate {
    type: number
    sql: ${TABLE}."INTEREST_RATE" ;;
  }

  dimension: interest_rate_calculation_type {
    type: string
    sql: ${TABLE}."INTEREST_RATE_CALCULATION_TYPE" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension_group: next_renewal {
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
    sql: ${TABLE}.CAST(${TABLE}."NEXT_RENEWAL_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: owner_id {
    type: number
    sql: ${TABLE}."OWNER_ID" ;;
  }

  dimension: platform_fee {
    type: number
    sql: ${TABLE}."PLATFORM_FEE" ;;
  }

  dimension: platform_fee_type {
    type: string
    sql: ${TABLE}."PLATFORM_FEE_TYPE" ;;
  }

  dimension: remover_user_id {
    type: number
    sql: ${TABLE}."REMOVER_USER_ID" ;;
  }

  dimension: renewal_term {
    type: string
    sql: ${TABLE}."RENEWAL_TERM" ;;
  }

  dimension: setup_fee {
    type: number
    sql: ${TABLE}."SETUP_FEE" ;;
  }

  dimension: shield_msa_datum_id {
    type: number
    sql: ${TABLE}."SHIELD_MSA_DATUM_ID" ;;
  }

  dimension: shield_sow_id {
    type: number
    sql: ${TABLE}."SHIELD_SOW_ID" ;;
  }

  dimension_group: sow_created {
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
    sql: ${TABLE}.CAST(${TABLE}."SOW_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: sow_effective {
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
    sql: ${TABLE}.CAST(${TABLE}."SOW_EFFECTIVE_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: special_clause {
    type: string
    sql: ${TABLE}."SPECIAL_CLAUSE" ;;
  }

  dimension: state {
    type: string
    sql: ${TABLE}."STATE" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: [name]
  }
}
