view: dim_anon_report_organizations {
  sql_table_name:
   -- if dev -- dev_analytics.extras.dim_anon_report_organizations
   -- if prod -- analytics.extras.dim_anon_report_organizations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:04/25/25;;
## Updated date:04/25/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: organization_uuid {
    type: string
    sql: ${TABLE}.organization_uuid ;;
    description: "The UUID of each organization in the Deel platform."
  }

  dimension: anon_report_organization_id {
    type: string
    hidden: yes
    sql: ${TABLE}.anon_report_organization_id ;;
    description: "Unique Identifier"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "Name of the organization"
  }

  dimension: organization_url {
    type: string
    sql: ${TABLE}.organization_url ;;
    description: "URL of the organization"
  }

  dimension: is_anonymous_report_enabled {
    type: yesno
    sql: ${TABLE}.is_anonymous_report_enabled ;;
    description: "Enable anonymous report for the organization"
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
    description: "Date of record creation"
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
    description: "Date of record update"
  }

#}

}
