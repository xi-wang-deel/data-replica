view: derived_third_parties_missing_by_entity {
  derived_table: {
    sql: with list_tp as (
                select
                    third_party_country,
                    third_party_id,
                    third_party_name,
                    min(created_at) as first_third_party_configured_at,
                    max(created_at) as last_third_party_configured_at,
                  from analytics.dbt_payroll.dim_third_parties
                group by all
                ),

            last_experience_type as (
            select
                payroll_legal_entity_id,
                experience_type,
                row_number() over (partition by payroll_legal_entity_id order by cycle_start_date desc) as desc_rn
            from analytics.dbt_payroll.fact_payroll_cycles
            ),

            tp as (
            select
            le.legal_entity_id,
            le.legal_entity_name,
            list_tp.third_party_id,
            le.country_code,
            list_tp.third_party_name,
            list_tp.first_third_party_configured_at,
            list_tp.last_third_party_configured_at,
            let.experience_type,
            tp.third_party_country,
            tp.third_party_type,
            tp.default_payer,
            tp.remittance_cadence,
            tp.remittance_cadence_description,
            tp.original_name,
            tp.full_name,
            tp.address_line_1,
            tp.address_line_2,
            tp.city,
            tp.province_state,
            tp.country_code as third_party_country_code,
            tp.bank_name,
            tp.bank_country_code,
            tp.currency,
            tp.iban,
            tp.created_at as third_party_created_at,
            tp.updated_at as third_party_updated_at,
            tp.third_party_id is null as is_missing
            from analytics.dbt_postgres_rds.dim_legal_entity as le
                left join list_tp
                    on le.country_code = list_tp.third_party_country
                left join analytics.dbt_payroll.dim_third_parties as tp
                    on le.legal_entity_id = tp.legal_entity_id
                    and list_tp.THIRD_PARTY_ID = tp.THIRD_PARTY_ID
                left join last_experience_type as let
                    on let.PAYROLL_LEGAL_ENTITY_ID = le.legal_entity_id
                    and desc_rn = 1
            where let.experience_type is not null
            )

            select
                *
            from tp ;;
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
  }

  dimension: third_party_id {
    type: string
    sql: ${TABLE}."THIRD_PARTY_ID" ;;
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }

  dimension: third_party_name {
    type: string
    sql: ${TABLE}."THIRD_PARTY_NAME" ;;
  }

  dimension_group: first_third_party_configured {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_THIRD_PARTY_CONFIGURED_AT" ;;
  }

  dimension_group: last_third_party_configured {
    type: time
    datatype: datetime
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."LAST_THIRD_PARTY_CONFIGURED_AT" ;;
  }

  dimension: experience_type {
    type: string
    sql: ${TABLE}."EXPERIENCE_TYPE" ;;
  }

  dimension: third_party_country {
    type: string
    sql: ${TABLE}."THIRD_PARTY_COUNTRY" ;;
  }

  dimension: third_party_type {
    type: string
    sql: ${TABLE}."THIRD_PARTY_TYPE" ;;
  }

  dimension: default_payer {
    type: string
    sql: ${TABLE}."DEFAULT_PAYER" ;;
  }

  dimension: remittance_cadence {
    type: string
    sql: ${TABLE}."REMITTANCE_CADENCE" ;;
  }

  dimension: remittance_cadence_description {
    type: string
    sql: ${TABLE}."REMITTANCE_CADENCE_DESCRIPTION" ;;
  }

  dimension: original_name {
    type: string
    sql: ${TABLE}."ORIGINAL_NAME" ;;
  }

  dimension: full_name {
    type: string
    sql: ${TABLE}."FULL_NAME" ;;
  }

  dimension: address_line_1 {
    type: string
    sql: ${TABLE}."ADDRESS_LINE_1" ;;
  }

  dimension: address_line_2 {
    type: string
    sql: ${TABLE}."ADDRESS_LINE_2" ;;
  }

  dimension: city {
    type: string
    sql: ${TABLE}."CITY" ;;
  }

  dimension: province_state {
    type: string
    sql: ${TABLE}."PROVINCE_STATE" ;;
  }

  dimension: third_party_country_code {
    type: string
    sql: ${TABLE}."THIRD_PARTY_COUNTRY_CODE" ;;
  }

  dimension: bank_name {
    type: string
    sql: ${TABLE}."BANK_NAME" ;;
  }

  dimension: bank_country_code {
    type: string
    sql: ${TABLE}."BANK_COUNTRY_CODE" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: iban {
    type: string
    sql: ${TABLE}."IBAN" ;;
  }

  dimension_group: third_party_created_at {
    type: time
    sql: ${TABLE}."THIRD_PARTY_CREATED_AT" ;;
  }

  dimension_group: third_party_updated_at {
    type: time
    sql: ${TABLE}."THIRD_PARTY_UPDATED_AT" ;;
  }

  dimension: is_missing {
    type: yesno
    sql: ${TABLE}."IS_MISSING" ;;
  }

  measure: count_missing_third_parties {
    type: count_distinct
    sql: ${TABLE}.third_party_id ;;
    filters: [is_missing: "true"]
    drill_fields: [detail*]
    description: "Count distinct missing third parties"
  }

  set: detail {
    fields: [
      legal_entity_id,
      legal_entity_name,
      third_party_id,
      country_code,
      third_party_name,
      first_third_party_configured_date,
      last_third_party_configured_date,
      experience_type,
      is_missing
    ]
  }
}
