view: gong_calls {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_sales.gong_calls
   -- if prod -- analytics.dbt_sales.gong_calls
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MIGUEL_CHAMBEL' ;;
## Created date:08/22/24;;
## Updated date:08/22/24;;
## Description:' dim table with information on all completed calls, the number of primary product mentions and the primary sales and non sales speaker  ';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: ""
  }

  dimension: call_id {
    type: string
    sql: ${TABLE}.call_id ;;
    description: "This is the Gong id for the conversation."
  }

  dimension: conversation_key {
    type: string
    sql: ${TABLE}.conversation_key ;;
    description: "This a Gong identifier that is present in most of the raw Gong data tables. We use it as the join for most tables."
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}.opportunity_id ;;
    description: "The opportunity ID is connected to the conversation by Gong. In this code we take the opportunity in the earliest stage only as this will give us an idea of when the call happens in the sales cycle."
  }

  dimension: call_language {
    type: string
    sql: ${TABLE}.call_language ;;
    description: "The language used during the call."
  }

  dimension: min_stage_name {
    type: string
    sql: ${TABLE}.min_stage_name ;;
    description: "The opportunity stage. If there are multiple opportunities associated with a call then it's the earliest stage."
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "THe primary product is used here to show the product in the opportunity as well as the proiduct spoken about in the call."
  }

  dimension: call_duration_seconds {
    type: number
    sql: ${TABLE}.call_duration_seconds ;;
    description: "Duration of the call in seconds."
  }

  dimension: total_attendees {
    type: number
    sql: ${TABLE}.total_attendees ;;
    description: "Number of people that attended the call."
  }

  dimension: total_deel_attendees {
    type: number
    sql: ${TABLE}.total_deel_attendees ;;
    description: "All attendees with deel.com in their email adress"
  }

  dimension: total_product_mentions {
    type: number
    sql: ${TABLE}.total_product_mentions ;;
    description: "The number of mentions of a primary product"
  }

  dimension: primary_sales_user_id {
    type: string
    sql: ${TABLE}.primary_sales_user_id ;;
    description: "The primary sales user is based of the deel attendee with a role of Account Executive that spoke more than the other speakers with the same role in the call"
  }

  dimension: primary_sales_user_email_address {
    type: string
    sql: ${TABLE}.primary_sales_user_email_address ;;
    description: "The email of the primary sales user"
  }

  dimension: primary_sales_user_job_title {
    type: string
    sql: ${TABLE}.primary_sales_user_job_title ;;
    description: "The job title of the primary sales user"
  }

  dimension: primary_sales_user_proportion_time_talking {
    type: number
    sql: ${TABLE}.primary_sales_user_proportion_time_talking ;;
    description: "The proportion of time the sales user spoke in the call vs the total call time"
  }

  dimension: primary_non_sales_user_id {
    type: string
    sql: ${TABLE}.primary_non_sales_user_id ;;
    description: "The primary non sales user is based of the deel attendee who doesn't have a role of AccountExecutive that spoke more than the other speakers."
  }

  dimension: primary_non_sales_user_email_address {
    type: string
    sql: ${TABLE}.primary_non_sales_user_email_address ;;
    description: "The email of the primary non sales user"
  }

  dimension: primary_non_sales_user_job_title {
    type: string
    sql: ${TABLE}.primary_non_sales_user_job_title ;;
    description: "The job title of the primary non sales user"
  }

  dimension: primary_non_sales_user_proportion_time_talking {
    type: number
    sql: ${TABLE}.primary_non_sales_user_proportion_time_talking ;;
    description: "The proportion of time the non sales user spoke in the call vs the total call time"
  }

  dimension_group: start {
    type: time
    timeframes: [date,week,month,quarter,year]
    sql: ${TABLE}.call_start_date ;;
    description: "The date that the call started"
  }


}
