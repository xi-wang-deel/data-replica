view: fact_webhook_subscriptions_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.connectivity.fact_webhook_subscriptions_monthly
   -- if prod -- analytics.connectivity.fact_webhook_subscriptions_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:04/26/24;;
## Updated date:09/27/24;;
## Description:'This model returns active webhook subscriptions for each month, with one row per month per webhook.';;

#}

##################
#------SETS------#
##################

#{

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.pk ;;
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension_group: Activity {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date ;;
    description: "The day of activity."
  }


  dimension: webhook_id {
    type: string
    sql: ${TABLE}.webhook_id ;;
    description: "ID of the webhook."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "ID of the organization who sent the request."
  }

  dimension: webhook_name {
    type: string
    sql: ${TABLE}.webhook_name ;;
    description: "Name of the webhook, displayed in Deel UI."
  }

  dimension: api_version {
    type: string
    sql: ${TABLE}.api_version ;;
    description: "Version of the webhooks service."
  }

  dimension: webhook_url {
    type: string
    sql: ${TABLE}.webhook_url ;;
    description: "URL to send webhook event to."
  }

  dimension: webhook_events {
    type: string
    sql: ${TABLE}.webhook_events ;;
    description: "Space separated list of webhooks events."
  }

  dimension: webhook_type {
    type: string
    sql: ${TABLE}.webhook_type ;;
    description: "Type of the webhook. Can be one of:
    'internal': subscription URL contains deel.com, used by internal teams.
    'indirect': subscription URL contains zapier.com.
    'direct': proxy for the rest"
  }

  dimension: webhook_description {
    type: string
    sql: ${TABLE}.webhook_description ;;
    description: "Description of the webhook."
  }

  dimension: is_internal {
    type: yesno
    sql: ${TABLE}.is_internal ;;
    description: "True if the webhook was created by Deel."
  }

  dimension: is_hidden {
    type: yesno
    sql: ${TABLE}.is_hidden ;;
    description: "True if this subscription is not be shown in the Deel UI."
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
    description: "The timestamp when the row was created."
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
    description: "The timestamp when the row was updated."
  }

  dimension_group: valid_from {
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
    sql: ${TABLE}.valid_from ;;
    description: "The timestamp when this snapshot row was first inserted."
  }

  dimension_group: valid_to {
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
    sql: ${TABLE}.valid_to ;;
    description: "The timestamp when this row became invalidated."
  }

#}

##################
#----MEASURES----#
##################

#{
#}

}
