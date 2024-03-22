view: document_templates {
   sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_framework.document_templates
    -- if prod -- analytics.dbt_deel_framework.document_templates
    ;;


  set: details {
    fields: [
      document_template_id,
      organization_id,
      type,
      name
    ]
  }
  dimension: document_template_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."DOCUMENT_TEMPLATE_ID" ;;
  }
  dimension_group: created_at {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: creator_id {
    type: number
    sql: ${TABLE}."CREATOR_ID" ;;
  }
  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }
  dimension_group: disabled_at {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."DISABLED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: template_id {
    type: number
    sql: ${TABLE}."TEMPLATE_ID" ;;
  }
  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }
  dimension_group: updated_at {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: worker_document_requirement_id {
    type: number
    sql: ${TABLE}."WORKER_DOCUMENT_REQUIREMENT_ID" ;;
  }
  measure: count_document_template_id {
    type: count_distinct
    sql: ${TABLE}."DOCUMENT_TEMPLATE_ID" ;;
    drill_fields: [details*]
  }
}
