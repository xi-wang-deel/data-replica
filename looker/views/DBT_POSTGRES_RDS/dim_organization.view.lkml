view: dim_organization {
  sql_table_name: "DBT_POSTGRES_RDS"."DIM_ORGANIZATION"
    ;;
  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: number
    hidden:  yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension_group: first_revenue_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_REVENUE_DATE" ;;
  }

  dimension_group: first_not_zero_revenue_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_NOT_ZERO_REVENUE_DATE" ;;
  }

  dimension: account_id {
    type: number
    hidden:  yes
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: company_name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: legal_company_name {
    type: string
    sql: ${TABLE}."LEGAL_COMPANY_NAME" ;;
  }

  dimension: is_fake_org {
    type: yesno
    sql: ${TABLE}."IS_FAKE_ORG" ;;
  }

  dimension: domain {
    type: string
    sql: ${TABLE}."DOMAIN" ;;
  }

  dimension: company_type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: billing_country_code {
    type: string
    sql: ${TABLE}."BILLING_COUNTRY_CODE" ;;
  }

  dimension: legal_entity_country_code {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_COUTRY_CODE" ;;
  }

  dimension: source {
    type: string
    sql: ${TABLE}."SOURCE" ;;
  }

  dimension: company_size {
    type: string
    sql: ${TABLE}."COMPANY_SIZE_SEGMENT" ;;
  }

  dimension: company_segment {
    type: string
    sql: ${TABLE}."COMPANY_SEGMENT" ;;
  }

  dimension: industry {
    type: string
    sql: ${TABLE}."INDUSTRY" ;;
  }

  dimension: account_owner {
    type: string
    sql: ${TABLE}."ACCOUNT_OWNER" ;;
  }

  dimension: owner_id {
    type: string
    hidden:  yes
    sql: ${TABLE}."OWNER_ID" ;;
  }

  dimension: csm {
    type: string
    sql: ${TABLE}."CSM" ;;
  }

  dimension: csm_tier {
    type: string
    sql: ${TABLE}."CS_CUSTOMER_TIER" ;;
  }

  dimension: csm_id {
    type: string
    hidden:  yes
    sql: ${TABLE}."CSM_ID" ;;
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
  }

  dimension: marketing_channel {
    type: string
    sql: ${TABLE}."MARKETING_CHANNEL" ;;
  }

  dimension: marketing_campaign {
    type: string
    sql: ${TABLE}."MARKETING_CAMPAIGN" ;;
  }

  dimension: marketing_ad {
    type: string
    sql: ${TABLE}."MARKETING_AD" ;;
  }

  dimension: partner_ref_code {
    type: string
    sql: ${TABLE}."PARTNER_REF_CODE" ;;
  }

  measure: count {
    type: count
    drill_fields: [id, legal_company_name, company_name, account_owner, csm]
  }

  measure: count_distinct {
    type: count_distinct
    sql: ${id} ;;
    drill_fields: [id, legal_company_name, company_name, account_owner, csm]
  }
}
