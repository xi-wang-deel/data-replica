view: dim_organization_custom_domains {
  sql_table_name:
   -- if dev -- dev_analytics.connectivity.dim_organization_custom_domains
   -- if prod -- analytics.connectivity.dim_organization_custom_domains
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:09/18/24;;
## Updated date:09/18/24;;
## Description:'This table provides organization custom domains, including their logos and brand colors, with one row per domain. Custom domains allow clients to customize their Deel interface with their own branding.';;

#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
      custom_domain_id,
      organization_id,
      custom_domain_name,
      login_type,
      is_logo_added,
      is_color_added,
      is_custom_domain_added,
      is_setup_completed,
      is_whitelabel_org,
      custom_domain_created_at_raw
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: custom_domain_id {
    type: string
    sql: ${TABLE}.custom_domain_id ;;
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: custom_domain_name {
    type: string
    sql: ${TABLE}.custom_domain_name ;;
    description: "Custom domain name, e.g. something.deel.team
    A customized subdomain allows clients to have a specialized Deel interface mirrored to their very own subdomain."
  }

  dimension: login_type {
    type: string
    sql: ${TABLE}.login_type ;;
    description: "Type of login, e.g. normal, okta, azure, or saml."
  }

  dimension: is_logo_added {
    type: yesno
    sql: ${TABLE}.is_logo_added ;;
    description: "Flags if there is a logo added."
  }

  dimension: is_color_added {
    type: yesno
    sql: ${TABLE}.is_color_added ;;
    description: "Flags if there is a color added."
  }

  dimension: is_custom_domain_added {
    type: yesno
    sql: ${TABLE}.is_custom_domain_added ;;
    description: "Flags if there is custom domain added."
  }

  dimension: is_setup_completed {
    type: yesno
    sql: ${TABLE}.is_setup_completed ;;
    description: "Flags if setup is completed."
  }

  dimension: is_whitelabel_org {
    type: yesno
    sql: ${TABLE}.is_whitelabel_org ;;
    description: "Flags if the organization is enabled the Whitelabel setting."
  }

  dimension_group: custom_domain_created_at {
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
    sql: ${TABLE}.custom_domain_created_at ;;
    description: "Timestamp when the custom domain is created."
  }

  dimension_group: custom_domain_updated_at {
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
    sql: ${TABLE}.custom_domain_updated_at ;;
    description: "The timestamp when the row was updated."
  }

#}

##################
#----MEASURES----#
##################

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count unique organizations."
  }

  measure: count_white_label_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_whitelabel_org: "yes"]
    drill_fields: [detail*]
    description: "Count unique white label organizations."
  }

  measure: count_setup_completed_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_setup_completed: "yes"]
    drill_fields: [detail*]
    description: "Count unique complete setup organizations."
  }

  measure: count_logo_added_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_logo_added: "yes"]
    drill_fields: [detail*]
    description: "Count unique logo added organizations."
  }

  measure: count_color_added_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_color_added: "yes"]
    drill_fields: [detail*]
    description: "Count unique color added organizations."
  }

  measure: count_custom_domain_added_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_custom_domain_added: "yes"]
    drill_fields: [detail*]
    description: "Count unique custom domain added organizations."
  }

  measure: count_custom_domain_id {
    type: count_distinct
    sql: ${custom_domain_id} ;;
    group_label: "custom domain measures"
    drill_fields: [detail*]
    description: "Count unique custom domain ids."
  }

  measure: count_custom_domain_name {
    type: count_distinct
    sql: ${custom_domain_name} ;;
    drill_fields: [detail*]
    group_label: "custom domain measures"
    description: "Count unique custom_domain_name."
  }

}
