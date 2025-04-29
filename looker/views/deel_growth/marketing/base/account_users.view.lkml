view: account_users {
  sql_table_name:
    -- if dev -- dev_analytics.marketing.client_intelligence_account_users
    -- if prod -- analytics.marketing.client_intelligence_account_users
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NILAY TURMEN' ;;
## Created date:10/04/25;;
## Updated date:10/04/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################


  dimension: account_user_id {
    group_label: "IDs"
    type: string
    primary_key: yes
    sql: ${TABLE}.account_user_id ;;
    description: "Surrogate key generated from lead ID if one exists, otherwise contact ID"
  }

  dimension: contact_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.contact_id ;;
    description: "Identifier for a contact in Salesforce"
    link: {
      label: "View Contact in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Contact/{{ value }}/view"
    }
  }

  dimension: management_level_enriched {
    group_label: "Enrichment"
    type: string
    sql: ${TABLE}.management_level_enriched ;;
    description: "Management level of the account user"
  }

  dimension: lead_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.lead_id ;;
    description: "Identifier for a lead in Salesforce"
    link: {
      label: "View Lead in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Lead/{{ value }}/view"
    }
  }

  dimension: account_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.account_id ;;
    description: "Account ID tied to the user's Contact on Salesforce"
    link: {
      label: "View Account in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Account/{{ value }}/view"
    }
  }

  dimension: prospect_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.prospect_id ;;
    description: "Surrogate key composed of contact ID | lead ID."
  }

  dimension: has_excluded_email_domain {
    type: yesno
    sql: ${TABLE}.has_excluded_email_domain ;;
    description: "Flag indicating if user has an email domain that should be excluded from lead scoring."
  }

  dimension: lifecycle_status {
    type: string
    sql: ${TABLE}.account_user_lifecycle_status ;;
    description: "Indicates whether the account user was classified as `new` or `existing` at the time of the creation."
  }

  dimension: last_marketing_qualified_reason {
    hidden: yes
    type: string
    sql: ${TABLE}.account_user_last_marketing_qualified_reason ;;
    description: "The most recent marketing qualified reason assigned to account user."
  }

  dimension: last_product_of_interest {
    hidden: yes
    type: string
    sql: ${TABLE}.account_user_last_product_of_interest ;;
    description: "The product from the most recent property assignment of user, used for efficient routing."
  }

  dimension: products_of_interest {
    type: string
    sql: ${TABLE}.account_user_products_of_interest ;;
    description: "The list of products reconciled from all marketing interactions of the account user."
  }

  dimension: account_user_event_history {
    hidden: yes
    type: string
    sql: ${TABLE}.account_user_event_history ;;
    description: "A record of the account user's interactions over time."
  }

  dimension_group: last_marketing_qualified {
    hidden: yes
    type: time
    timeframes: [date, day_of_month, week, month, quarter, year, raw]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.account_user_last_marketing_qualified_at ;;
    description: "The most recent marketing qualified time stamped to account user."
  }


  dimension: job_title_enriched {
    group_label: "Enrichment"
    type: string
    sql: ${TABLE}.job_title_enriched ;;
    description: "Job title the account user."
  }


  dimension: department_enriched {
    group_label: "Enrichment"
    type: string
    sql: ${TABLE}.department_enriched ;;
    description: "Department of the account user."
  }

  dimension_group: account_user_created {
    view_label: "Pipeline Timing"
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
    sql: ${TABLE}.account_user_created_at ;;
    description: "The timestamp of when the account user was created (first of the creation time of the associated contact/lead)."
  }


  dimension: city_enriched {
    group_label: "Enrichment"
    type: string
    sql: ${TABLE}.city_enriched ;;
    description: "City where the account user is based."
  }

  dimension: country_enriched {
    group_label: "Enrichment"
    type: string
    sql: ${TABLE}.country_enriched ;;
    description: "City where the account user is based."
  }

  dimension: admin_role_enriched {
    group_label: "Enrichment"
    type: string
    sql: ${TABLE}.admin_role_enriched ;;
    description: "Role of the account user in Deel admin."
  }

  dimension: account_user_status {
    group_label: "Enrichment"
    type: string
    sql: ${TABLE}.account_user_status ;;
    description: "Status of the account user's contact in Salesforce"
  }

}
