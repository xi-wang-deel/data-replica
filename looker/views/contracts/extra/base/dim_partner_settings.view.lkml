view: dim_partner_settings {
  sql_table_name:
   -- if dev -- dev_analytics.extras.dim_partner_settings
   -- if prod -- analytics.extras.dim_partner_settings
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:04/01/25;;
## Updated date:04/01/24;;
## Description:'Final model for the deel_vsm.partner_settings source to store partner settings information.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: partner_setting_id {
    group_label: "IDs"
    primary_key: yes
    type: string
    sql: ${TABLE}.partner_setting_id ;;
    description: "PK of the table"
  }

  dimension: organization_id {
    group_label: "IDs"
    hidden: yes
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization FK"
  }

  dimension: app_experience {
    type: string
    sql: ${TABLE}.app_experience ;;
    description: "App experience for the partner. UPSELL or FULL means the organization has been activated for the Deel Talent product."
  }

  dimension_group: created_at {
    group_label: "Organization dates"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp of create of the record"
  }

  dimension_group: updated_at {
    group_label: "Organization dates"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp of update of the record"
  }

#}

##################
#---MEASURES---#
##################

#{

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count of organizations"
  }

  measure: count_organizations_full {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [app_experience: "FULL"]
    description: "Count of organizations that have been activated for the Deel Talent product"
  }

#}

}
