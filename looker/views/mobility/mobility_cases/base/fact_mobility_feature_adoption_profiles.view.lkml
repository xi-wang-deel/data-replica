view: fact_mobility_feature_adoption_profiles {
  sql_table_name: 
   -- if dev -- dev_analytics.mobility.fact_mobility_feature_adoption_profiles
   -- if prod -- analytics.mobility.fact_mobility_feature_adoption_profiles
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'FLORIS_EEKEN' ;;
## Created date:07/29/25;;
## Updated date:07/29/25;;
## Description:'This model is intended to provide a profile-level view of feature adoption events to supplement the existing feature adoption model.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: activity_event_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.activity_event_id ;;
    description: "Unique identifier of the activity event."
  }

  dimension: reporting_date {
    type: date
    sql: ${TABLE}.reporting_date ;;
    description: "The date for which the data is reported. This is derived from the created_at field in the source data."
  }

  dimension: event_name {
    type: string
    sql: ${TABLE}.event_name ;;
    description: "The name of the event, derived by concatenating the resource and action fields in lowercase with an underscore."
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "Generic ID through which this model can belong to multiple other models (Polymorphism)"
  }

  dimension: profile_name {
    type: string
    sql: ${TABLE}.profile_name ;;
    description: "The signature name of the profile attached to the event which is derived from deel_public__profile__signature"
  }

#}

}
