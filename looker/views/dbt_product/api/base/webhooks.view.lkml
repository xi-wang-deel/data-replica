view: webhooks {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.webhooks
    -- if prod -- analytics.dbt_product.webhooks
    ;;

  dimension: webhook_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."WEBHOOK_ID" ;;
    description: "Primary key."
  }
  dimension: api_version {
    type: string
    sql: ${TABLE}."API_VERSION" ;;
  }
  dimension_group: created {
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
  dimension_group: deleted {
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
    sql: ${TABLE}."DELETED_AT" ;;
  }
  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
    description: "Description of a webhook."
  }
  dimension: events {
    type: string
    sql: ${TABLE}."EVENTS" ;;
  }
  dimension: is_hidden {
    type: yesno
    sql: ${TABLE}."IS_HIDDEN" ;;
    description: "True if a webhook is hidden."
  }
  dimension: is_internal {
    type: yesno
    sql: ${TABLE}."IS_INTERNAL" ;;
    description: "True if a webhook was created by Deel."
  }
  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
    description: "Name of a webhook."
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
    description: "Id of an organization."
  }
  dimension: signing_key {
    type: string
    sql: ${TABLE}."SIGNING_KEY" ;;
  }
  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
    description: "Status of a webhook."
  }
  dimension_group: updated {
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }
  dimension: url {
    type: string
    sql: ${TABLE}."URL";;
    link: {
    label: "Webhook link"
    url: "{{ url }}"
  }
  }
  measure: count_distinct_webhook_id{
    type: count_distinct
    sql: ${webhook_id} ;;
    drill_fields: [webhook_id, name, organization_id]
    description: "The unique number of webhook_ids."
  }
  measure: count_distinct_url{
    type: count_distinct
    sql: ${url};;
    drill_fields: [webhook_id, name, organization_id]
    description: "The unique number of urls."
  }
}
