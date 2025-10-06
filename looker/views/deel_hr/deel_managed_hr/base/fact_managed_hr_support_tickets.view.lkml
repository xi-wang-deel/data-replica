view: fact_managed_hr_support_tickets {
  sql_table_name:
   -- if dev -- dev_analytics.deel_hr.fact_managed_hr_support_tickets
   -- if prod -- analytics.deel_hr.fact_managed_hr_support_tickets
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO_RABAJOLI' ;;
## Created date:04/25/25;;
## Updated date:04/25/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: managed_hr_support_ticket_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.managed_hr_support_ticket_id ;;
    description: "Primary key"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID from public.Organizations"
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
    description: "Deel backend profile id"
  }

  dimension: zendesk_ticket_id {
    type: number
    sql: ${TABLE}.zendesk_ticket_id ;;
    description: "Zendesk ticket id"
  }

  dimension: product_activation_id {
    type: number
    sql: ${TABLE}.product_activation_id ;;
    description: "Product activation reference id"
  }

  dimension: self_managed_ticket_id {
    type: number
    sql: ${TABLE}.self_managed_ticket_id ;;
    description: "Self Managed support tickets ID"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "ISO 3166-1 Alpha-2 country code"
  }

  dimension: request_type {
    type: string
    sql: ${TABLE}.request_type ;;
    description: "Request type"
  }

  dimension: request_category {
    type: string
    sql: ${TABLE}.request_category ;;
    description: "Request category"
  }

  dimension: request_sub_category {
    type: string
    sql: ${TABLE}.request_sub_category ;;
    description: "Request sub category"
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
    description: "Record creation timestamp"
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
    description: "Record update timestamp"
  }

  dimension_group: deleted_at {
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
    sql: ${TABLE}.deleted_at ;;
    description: "Record deletion timestamp"
  }

#}


##################
#---MEASURES---#
##################

}
