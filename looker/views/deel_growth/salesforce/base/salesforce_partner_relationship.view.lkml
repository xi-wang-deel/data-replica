view: salesforce_partner_relationship {
  sql_table_name:

    -- if dev -- dev_analytics.salesforce.salesforce_partner_relationship
    -- if prod -- analytics.salesforce.salesforce_partner_relationship
    ;;

##################
#---VIEW ADMIN---#
##################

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

  dimension: partner_relationship_id {
    type: string
    group_label: "IDs"
    primary_key: yes
    sql: ${TABLE}.partner_relationship_id ;;
    description: "ID of the partner relationship"
  }

  dimension: opportunity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.opportunity_id ;;
    description: "ID of the opportunity"
  }

  dimension: account_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.partner_account_id ;;
    description: "ID of the account"
  }

  dimension: original_partner_account_owner_manager_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.original_partner_account_owner_manager_id ;;
    description: "ID of the original manager of the original partner account owner of a given account/opportunity"
  }

  dimension: opportunity_partner_owner_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.opportunity_partner_owner_id ;;
    description: "ID of the owner of the opportunity listed on the partnership relationship account"
  }

  dimension: original_partner_account_owner_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.original_partner_account_owner_id ;;
    description: "ID of the original user who was the partner manager of a given account/opportunity"
  }

  dimension: credited_partner_account_owner_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.credited_partner_account_owner_id ;;
    description: "ID of the credited user who is the partner manager of a given account/opportunity"
  }

  dimension: partner_account_owner_manager_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.partner_account_owner_manager_id ;;
    description: "ID of the manager of the current owner of the partner account"
  }

  dimension: partner_account_owner_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.partner_account_owner_id ;;
    description: "ID of the current owner of the partner account"
  }

  dimension: partner_account_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.partner_account_id ;;
    description: "Account ID of the partner account"
  }

  dimension: partner_channel {
    type: string
    group_label: "Partner Dimension"
    sql: ${TABLE}.partner_channel ;;
    description: "Channel associated with the partner account, based on Account object in Salesforce"
  }

  dimension: account_domain {
    type: string
    group_label: "Partner Dimension"
    sql: ${TABLE}.partner_channel ;;
    description: "Domain associated with the account, e.g. Product, Services"
  }

  dimension: partner_sub_channel {
    type: string
    group_label: "Partner Dimension"
    sql: ${TABLE}.partner_sub_channel ;;
    description: "Sub Channel associated with the partner account, based on Account object in Salesforce"
  }

  dimension: partner_account_name {
    type: string
    group_label: "Partner Dimension"
    sql: ${TABLE}.partner_account_name ;;
    description: "Name of the partner account, based on the Account object in Salesforce"
  }

  dimension: partner_lead_source {
    type: string
    group_label: "Partner Dimension"
    sql: ${TABLE}.partner_lead_source ;;
    description: "Lead source of the partner generating the opportunity"
  }

  dimension: partner_priority {
    type: string
    group_label: "Partner Dimension"
    sql: ${TABLE}.partner_priority ;;
    description: "Priority of partner associated with the account, 1-3 or null, based on Account object in Salesforce"
  }

  dimension: partner_type {
    type: string
    group_label: "Partner Dimension"
    sql: ${TABLE}.partner_type ;;
    description: "The type of partner associated with the account"
  }

  dimension: type {
    type: string
    group_label: "Opportunity Dimension"
    sql: ${TABLE}.type ;;
    description: "Definition between new business or expansion"
  }

  dimension: is_partner_qualifying_source {
    type: string
    group_label: "Opportunity Dimension"
    sql: ${TABLE}.is_partner_qualifying_source ;;
    description: "Boolean field, will be true when it's a qualifying source"
  }

  dimension: partner_attribution_value {
    type: number
    group_label: "Partner Attribution"
    sql: ${TABLE}.partner_attribution_value ;;
    description: "Field used to measure the attribution revenue for a partner manager. It's used for managing partner crediting"
  }

  dimension: partner_manager_attribution_value {
    type: number
    group_label: "Partner Attribution"
    sql: ${TABLE}.partner_manager_attribution_value ;;
    description: "Field used to measure the attribution revenue for a partner manager. It's used for managing partner crediting"
  }

  dimension: partner_tier {
    type: string
    group_label: "Partner Dimension"
    sql: ${TABLE}.partner_tier ;;
    description: "Tier of the Partner Account. Can be Platinum, Gold, Silver or Bronze"
  }

  dimension_group: created_date {
    hidden: yes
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
    hidden: yes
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
