view: derived_third_parties_missing_by_entity {
derived_table: {
  sql: with list_tp as (
          select distinct
              third_party_country,
              third_party_id,
              third_party_name
          from analytics.dbt_payroll.dim_third_parties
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
      let.experience_type,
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
      where experience_type is not null
      ),

      missing_list as (
      select
          legal_entity_id,
          legal_entity_name,
          experience_type,
          country_code,
          listagg(THIRD_PARTY_NAME, ' - ') within group (order by THIRD_PARTY_NAME) as third_party_missing
      from tp
      where is_missing = true
      group by all
      )

      select
          *
      from missing_list ;;
}

measure: count {
  type: count
  drill_fields: [detail*]
}

dimension: legal_entity_id {
  type: number
  sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
}

dimension: legal_entity_name {
  type: string
  sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
}

dimension: experience_type {
  type: string
  sql: ${TABLE}."EXPERIENCE_TYPE" ;;
}

dimension: country_code {
  type: string
  sql: ${TABLE}."COUNTRY_CODE" ;;
}

dimension: third_party_missing {
  type: string
  sql: ${TABLE}."THIRD_PARTY_MISSING" ;;
}

set: detail {
  fields: [
    legal_entity_id,
    legal_entity_name,
    experience_type,
    country_code,
    third_party_missing
  ]
}
}
