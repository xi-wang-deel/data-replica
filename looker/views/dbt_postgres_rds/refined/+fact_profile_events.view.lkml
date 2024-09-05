include: "/looker/views/dbt_postgres_rds/base/fact_profile_events.view.lkml"
view: +fact_profile_events {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [profile_event_id,
            profile_id,
            platform,
            device,
            operating_system,
            device_screen_height,
            device_screen_width]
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

#{

  measure: number_logins {
    type: count_distinct
    sql: case when ${type} = 'login' then ${profile_event_id} end;;
    drill_fields: [detail*]
    description: "Measure for the total number of logins"
  }

  measure: number_events {
    type: count_distinct
    sql: ${profile_event_id} ;;
    drill_fields: [detail*]
    description: "Measure for the total number of events"
  }


}
