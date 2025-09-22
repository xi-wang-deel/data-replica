view: dim_account_user_enriched {
  sql_table_name:
  -- if dev -- dev_analytics.sales.dim_account_user_enriched
  -- if prod -- analytics.sales.dim_account_user_enriched
  ;;

  dimension: account_user_id {
    group_label: "IDs"
    type: string
    hidden: yes
    sql: ${TABLE}.account_user_id ;;
    description: "Surrogate key generated from lead ID if one exists, otherwise contact ID"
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

  dimension_group: never_bounce_verified {
    type: time
    timeframes: [time, raw, hour, date, week, month, quarter, year]
    sql: ${TABLE}.never_bounce_verified_at ;;
    description: "Region where the account user is based."
  }

  dimension: region_enriched {
    group_label: "Location"
    type: string
    label: "Region"
    sql: ${TABLE}.region_enriched ;;
    description: "Region where the account user is based."
  }

  dimension: country_enriched {
    group_label: "Location"
    type: string
    label: "Country"
    sql: ${TABLE}.country_enriched ;;
    description: "City where the account user is based."
  }

  dimension: city_enriched {
    group_label: "Location"
    type: string
    label: "City"
    sql: ${TABLE}.city_enriched ;;
    description: "City where the account user is based."
  }

  dimension: account_user_status {
    group_label: "Contact Status"
    type: string
    label: "Account User Status"
    sql: ${TABLE}.account_user_status ;;
    description: "Status of the account user's contact in Salesforce"
  }

  dimension: admin_role_enriched {
    group_label: "Contact Status"
    type: string
    label: "Admin Role"
    sql: ${TABLE}.admin_role_enriched ;;
    description: "Role of the account user in Deel admin."
  }

  dimension: account_user_lifecycle_status {
    group_label: "Contact Status"
    type: string
    label: "Lifecycle Status"
    sql: ${TABLE}.account_user_lifecycle_status ;;
    description: "Indicates whether the account user was classified as `new` or `existing` at the time of the creation."
  }

  dimension: management_level_enriched {
    group_label: "Enrichment"
    type: string
    label: "Management Level"
    sql: ${TABLE}.management_level_enriched ;;
  }

  dimension: department_enriched {
    group_label: "Enrichment"
    type: string
    label: "Department"
    sql: ${TABLE}.department_enriched ;;
    description: "Department of the account user."
  }

  dimension: job_title_enriched {
    group_label: "Enrichment"
    type: string
    label: "Job Title"
    sql: ${TABLE}.job_title_enriched ;;
    description: "Job title the account user."
  }

  dimension: partner_lead_source {
    group_label: "Contact Status"
    type: string
    sql: ${TABLE}.partner_lead_source ;;
    description: "Partner lead source the account user is attributed to based on a workflow on Hubspot."
  }

  dimension: never_bounce_status {
    group_label: "Contact Status"
    type: string
    sql: ${TABLE}.never_bounce_status ;;
    description: "Outcome of NeverBounce email verification for the lead/contact"
  }

  dimension: is_phone_number_enriched {
    group_label: "Booleans"
    type: yesno
    sql: coalesce(${TABLE}.direct_phone_number_enriched, ${TABLE}.mobile_phone_number_enriched) is not null;;
    description: "Phone number of the Prospect"
  }

  dimension: is_zoominfo_enriched {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_zoominfo_enriched;;
    description: "Boolean if Zoominfo is enriching the contact"
  }

  dimension: is_cognism_enriched {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_cognism_enriched;;
    description: "Boolean if Cognism is enriching the contact"
  }

  dimension: is_amplitude_enriched {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_amplitude_enriched;;
    description: "Boolean if Amplitude is enriching the contact"
  }
}
