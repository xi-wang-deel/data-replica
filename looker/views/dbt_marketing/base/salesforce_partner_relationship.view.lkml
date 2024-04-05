view: salesforce_partner_relationship {
  sql_table_name: dbt_marketing.salesforce_partner_relationship ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'KEVYN BORGES' ;;
## Created date:03/21/24;;
## Updated date:03/21/24;;
## Description: Model created to store the whole partner relantionships structures and connect with other salesforce objects ;;

#}

##################
#---DIMENSIONS---#
##################

  dimension: partner_relantionship_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.partner_relantionship_id ;;
    description: "ID of the partner relationship"
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}.opportunity_id ;;
    description: "ID of the opportunity"
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}.account_id ;;
    description: "ID of the account"
  }

  dimension: owner_id {
    type: string
    sql: ${TABLE}.owner_id ;;
    description: "ID of the user who owns the referral"
  }

  dimension: created_by_id {
    type: string
    sql: ${TABLE}.created_by_id ;;
    description: "ID of the user who created the partner relationship"
  }

  dimension: last_modified_by_id {
    type: string
    sql: ${TABLE}.last_modified_by_id ;;
    description: "ID of the user who modified the partner relationship"
  }

  dimension: partner_account_owner_manager_id {
    type: string
    sql: ${TABLE}.partner_account_owner_manager_id ;;
    description: "ID of the user who is the partner manager that owns the partner account"
  }

  dimension: partner_account_owner_id {
    type: string
    sql: ${TABLE}.partner_account_owner_id ;;
    description: "ID of the user who is the partner manager of a given account/opportunity"
  }

  dimension: partner_account_id {
    type: string
    sql: ${TABLE}.partner_account_id ;;
    description: "Account ID of the partner account"
  }

  dimension: partner_channel {
    type: string
    sql: ${TABLE}.referral_name ;;
    description: "Channel associated with the partner account"
  }



  dimension: partner_lead_source {
    type: string
    sql: ${TABLE}.partner_lead_source ;;
    description: "Lead source of the partner generating the opportunity"
  }

  dimension: partner_priority {
    type: string
    sql: ${TABLE}.partner_priority ;;
    description: "Priority of partner associated with the account, 1-3 or null"
  }

  dimension: qualifying_source_category {
    type: string
    sql: ${TABLE}.qualifying_source_category ;;
    description: "The last source that drives opportunity to be sales qualified. It is stamped by RevOps team.
It can be Inbound, Outbound, Partner or Other"
  }

  dimension: partner_type {
    type: string
    sql: ${TABLE}.partner_type ;;
    description: "The type of partner associated with the account"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Definition between new business or expansion"
  }

  dimension: partner_sub_channel {
    type: string
    sql: ${TABLE}.partner_sub_channel ;;
    description: "Sub channel associated with the partner account"
  }

  dimension: is_partner_qualifying_source {
    type: string
    sql: ${TABLE}.is_partner_qualifying_source ;;
    description: "Boolean field, will be true when it's a qualifying source"
  }

  dimension: partner_attribution_value {
    type: number
    sql: ${TABLE}.partner_attribution_value ;;
    description: "Field used to measure the attribution revenue for a partner manager. It's used for managing partner crediting"
  }

  dimension: partner_manager_attribution_value {
    type: number
    sql: ${TABLE}.partner_manager_attribution_value ;;
    description: "Field used to measure the attribution revenue for a partner manager. It's used for managing partner crediting"
  }

  dimension_group: created_date {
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
    sql: ${TABLE}.created_date ;;
    description: "Time when the partner relationship was created"
  }

  dimension_group: last_modified_date {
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
    sql: ${TABLE}.last_modified_date ;;
    description: "Time when the partner relationship was updated"
  }

}
