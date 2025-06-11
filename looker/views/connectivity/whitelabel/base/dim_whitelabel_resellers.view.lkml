view: dim_whitelabel_resellers {
  sql_table_name:
   -- if dev -- dev_analytics.connectivity.dim_whitelabel_resellers
   -- if prod -- analytics.connectivity.dim_whitelabel_resellers
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:07/22/24;;
## Updated date:10/01/24;;
## Description:' This table returns resellers that are potential clients of the Deel Whitelabel product, including their current enablement status and the time of enablement. ';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    type: string
    sql: ${TABLE}.pk ;;
    primary_key: yes
    hidden: yes
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "The name of the organization when registering on Deel platform"
    }

  dimension: client_category {
    type: string
    sql: ${TABLE}.client_category ;;
    description: "The category of Whitelabel client. Can be one of:
    'white-label reseller': organizations that are both resellers and have white-label product enabled;
    'reseller only': organizations that are resellers, but do not have white-label enabled;
    'white-label only': organizations that have white-label enabled but are not resellers"
  }

    dimension: legal_entity_country_code {
    type: string
    sql: ${TABLE}.legal_entity_country_code ;;
    description: "Country code of the legal entity of the organization with the most active contracts"
  }

  dimension: company_segment {
    type: string
    sql: ${TABLE}.company_segment ;;
    description: "Company segment from salesforce"
  }

  dimension: company_size_segment {
    type: string
    sql: ${TABLE}.company_size_segment ;;
    description: "Company size segment from salesforce"
  }

  dimension: industry {
    type: string
    sql: ${TABLE}.industry ;;
    description: "The industry the account's company is in"
  }

  dimension: is_whitelabel_enabled {
    type: yesno
    sql: ${TABLE}.is_whitelabel_enabled ;;
    description: "Boolean whether the whitelabel feature is enabled.
    Whitelabel is about offering aspects of the Deel platform whitelabelled, enabling staffing agencies, talent marketplaces, and enterprises to quickly offer global employment capabilities to their clients."
  }

  dimension: is_ai_enabled {
    type: yesno
    sql: ${TABLE}.is_ai_enabled ;;
    group_label: "AI enablement info"
    description: "Indicates whether Deel AI is enabled for at least one profile type."
  }

  dimension: profile_types_ai_enabled {
    type: string
    sql: ${TABLE}.profile_types_ai_enabled ;;
    group_label: "AI enablement info"
    description: "List of profile types for which Deel AI is enabled."
  }

  dimension: profile_types_ai_disabled {
    type: string
    sql: ${TABLE}.profile_types_ai_disabled ;;
    group_label: "AI enablement info"
    description: "List of profile types for which Deel AI is disabled."
  }

  dimension: deel_ai_settings {
    type: string
    sql: ${TABLE}.deel_ai_settings ;;
    group_label: "AI enablement info"
    description: "Deel AI settings per profile type."
  }

  dimension: custom_domain_url {
    type: string
    sql: ${TABLE}.custom_domain_url ;;
    group_label: "custom domain"
    description: "The requested custom domain URL."
  }

  dimension: custom_domain_status {
    type: string
    sql: ${TABLE}.custom_domain_status ;;
    group_label: "custom domain"
    description: "The status of the custom domain request, can be `pending` or `approved`."
  }

  dimension_group: custom_domain_request_created_at {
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
    group_label: "custom domain"
    sql: ${TABLE}.custom_domain_request_created_at ;;
    description: "Timestamp when custom domain request was created."
  }

  dimension_group: custom_domain_request_updated_at {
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
    group_label: "custom domain"
    sql: ${TABLE}.custom_domain_request_updated_at ;;
    description: "Timestamp when custom domain request was last updated."
  }

  dimension_group: organization_created_at {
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
    sql: ${TABLE}.organization_created_at ;;
    description: "Timestamp of creation"
  }

  dimension_group: whitelabel_enabled_at {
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
    sql: ${TABLE}.whitelabel_enabled_at ;;
    description: "Timestamp when the whitelabel feature was enabled."
  }

  dimension_group: reseller_tagged_at {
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
    sql: ${TABLE}.reseller_tagged_at ;;
    description: "Timestamp when the reseller was tagged in Deel Admin."
  }

#}

}
