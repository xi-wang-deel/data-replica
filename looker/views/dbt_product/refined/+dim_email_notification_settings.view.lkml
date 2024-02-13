include: "/looker/views/dbt_product/base/dim_email_notification_settings.view.lkml"
view: +dim_email_notification_settings {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [profile_id,
      organization_id,
      notification_format,
      group_template_description,
      group_template_title,
      daily_digest_hour,
      is_opt_out,
      created_at_raw
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{


#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: number_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Organizations that have a notification"
  }

  measure: number_profiles {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Profiles that have a notification"
  }

  measure: number_email_preferences {
    type: count_distinct
    sql: ${email_preferences_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of email preferences"
  }

  measure: opted_out_preferences {
    type: count_distinct
    sql: ${email_preferences_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of emails the profile has opted out of"
    filters: [is_opt_out: "true"]
  }

  measure: instant_preferences {
    type: count_distinct
    sql: ${email_preferences_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of emails the profile has chosen to receive individually"
    filters: [notification_format: "INSTANT"]
  }

  measure: consolidated_preferences {
    type: count_distinct
    sql: ${email_preferences_id} ;;
    drill_fields: [detail*]
    description: "Measure for the Number of emails the profile has chosen to receive in the daily digest"
    filters: [notification_format: "CONSOLIDATED"]
  }

  measure: pctg_consolidated_preferences {
    type: number
    sql: div0(${consolidated_preferences}, ${number_email_preferences}) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Measure for the pctg of emails the profile has chosen to receive in the daily digest"
  }

  measure: pctg_instant_preferences {
    type: number
    sql: div0(${instant_preferences}, ${number_email_preferences})  ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Measure for the pctg of emails the profile has chosen to receive individually"
  }

  measure: pctg_opted_out_preferences {
    type: number
    sql: div0(${opted_out_preferences}, ${number_email_preferences})  ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Measure for the pctg of emails the profile has chosen to opt out of"
  }

}
