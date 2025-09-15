view: fact_payroll_parsing_engine_batches {
  sql_table_name:
  -- if dev -- dev_analytics.payroll.fact_payroll_parsing_engine_batches
  -- if prod -- analytics.payroll.fact_payroll_parsing_engine_batches
  ;;

  dimension: batch_id {
    type: string
    sql: ${TABLE}."BATCH_ID" ;;
  }
  dimension: batch_name {
    type: string
    sql: ${TABLE}."BATCH_NAME" ;;
  }
  dimension: count_parsed_ids {
    type: number
    hidden: yes
    value_format_name: id
    sql: ${TABLE}."COUNT_PARSED_IDS" ;;
  }
  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }
  dimension_group: created_at {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: biweekly_start {
    label: "Biweekly Start"
    type: date
    sql:
    DATEADD(
      week,
      - MOD(
          DATEDIFF(
            week,
            DATE_TRUNC('week', DATE_TRUNC('year', CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ))),
            DATE_TRUNC('week', CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ))
          ),
          2
        ),
      DATE_TRUNC('week', CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ))
    )
  ;;
  }

  dimension: created_by_user_id {
    type: number
    sql: ${TABLE}."CREATED_BY_USER_ID" ;;
  }
  dimension: creator_email {
    type: string
    sql: ${TABLE}."CREATOR_EMAIL" ;;
  }
  dimension: creator_name {
    type: string
    sql: ${TABLE}."CREATOR_NAME" ;;
  }
  dimension: creator_manager_email {
    type: string
    sql: ${TABLE}."CREATOR_MANAGER_DEEL_WORK_EMAIL" ;;
  }
  dimension: creator_manager_name {
    type: string
    sql: ${TABLE}."CREATOR_MANAGER_NAME" ;;
  }
  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }
  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
  }
  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: organization_name {
    type: string
    sql: ${TABLE}."ORGANIZATION_NAME" ;;
  }
  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }
  dimension_group: template_created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."TEMPLATE_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: template_created_by_user_id {
    type: number
    sql: ${TABLE}."TEMPLATE_CREATED_BY_USER_ID" ;;
  }
  dimension: template_creator_email {
    type: string
    sql: ${TABLE}."TEMPLATE_CREATOR_EMAIL" ;;
  }
  dimension: template_creator_name {
    type: string
    sql: ${TABLE}."TEMPLATE_CREATOR_NAME" ;;
  }
  dimension: template_creator_manager_email {
    type: string
    sql: ${TABLE}."TEMPLATE_CREATOR_MANAGER_DEEL_WORK_EMAIL" ;;
  }
  dimension: template_creator_manager_name {
    type: string
    sql: ${TABLE}."TEMPLATE_CREATOR_MANAGER_NAME" ;;
  }
  dimension: template_description {
    type: string
    sql: ${TABLE}."TEMPLATE_DESCRIPTION" ;;
  }
  dimension: template_id {
    type: string
    sql: ${TABLE}."TEMPLATE_ID" ;;
  }
  dimension: template_name {
    type: string
    sql: ${TABLE}."TEMPLATE_NAME" ;;
  }
  dimension: deel_region {
    type: string
    sql: ${TABLE}."DEEL_REGION" ;;
  }
  dimension: sub_region {
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
  }
  dimension_group: template_updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."TEMPLATE_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: updated_at {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  measure: count {
    type: count
    drill_fields: [organization_name, batch_name, legal_entity_name, template_name]
  }
  measure: count_parsed_rows {
    type: sum
    drill_fields: [organization_name, batch_name, legal_entity_name, template_name]
    sql: ${TABLE}."COUNT_PARSED_IDS" ;;
  }
}
