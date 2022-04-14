view: 1099_tax_forms {
  sql_table_name: "DBT_PRODUCT"."FACT_TAX_1099_FORMS";;

  dimension: legal_entity_id {
    type: number
    primary_key: yes
    #hidden:  yes
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
    description: "Indicates Legal Entity ID"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
    description: "Indicates Legal Entity Name"
  }

  dimension: tax_year {
    type: string
    sql: ${TABLE}."YEAR" ;;
    description: "Indicates Tax Year Presented"
  }

  dimension: contractor_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
    description: "Indicates Contractor ID"
  }

  dimension: yearly_tax_amount_usd {
    type: number
    sql: ${TABLE}."YEARLY_TAX_AMOUNT_USD" ;;
    description: "Indicates Amount paid to Contractor in USD "
  }

  dimension: yearly_tax_extra_amount_usd {
    type: number
    sql: ${TABLE}."YEARLY_TAX_EXTRA_AMOUNT_USD" ;;
    description: "Indicates Amount paid to Contractor outside Deel"
  }

  dimension: yearly_tax_calculated_amount_usd {
    type: number
    sql: ${TABLE}."YEARLY_TAX_CALCULATED_AMOUNT_USD" ;;
    description: "Indicates Overall Amount paid to Contractor by Client in USD"
  }

  dimension: legal_entity_all_status {
    type: string
    hidden:  yes
    sql: ${TABLE}."ARRAY_ALL_STATUSES" ;;
    description: "ARRAY with  all forms Statuses for the presented Tax Year"
  }

  dimension: tax_form_id {
    type: number
    sql: ${TABLE}."TAX_FORM_ID" ;;
    description: "Tax FOrm ID"
  }

  dimension: tax_form_type {
    type: string
    sql: ${TABLE}."TAX_FORM_TYPE" ;;
    description: "Indicates Tax Form Type i.e W9 or W8"
  }

  dimension: tax_form_1099_id {
    type: number
    sql: ${TABLE}."TAX_FORM_1099S_ID" ;;
    description: "1099 Tax Form ID"
  }

  dimension: 1099_tax_form_status {
    type: string
    sql: ${TABLE}."TAX_FORM_STATUS" ;;
    description: "1099 Tax Form Status"
  }

  dimension_group: 1099_created_at {
    type: time
    timeframes: [
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."T1099_CREATED_AT" ;;
    description: "1099 Tax Form ID"
  }

  dimension_group: 1099_submitted_at {
    type: time
    timeframes: [
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."T1099_SUBMITTED_AT" ;;
    description: "1099 Tax Form ID"
  }

  measure: count {
    type: count
  }

  measure: count_distinct_legal_entities {
    type: count_distinct
    sql: ${legal_entity_id}  ;;
  }

  measure: count_distinct_contractors {
    type: count_distinct
    sql: ${contractor_id}  ;;
  }


}
