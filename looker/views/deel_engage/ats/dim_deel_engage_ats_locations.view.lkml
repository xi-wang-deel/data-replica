view: dim_deel_engage_ats_locations {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_ats_locations
   -- if prod -- analytics.engage.dim_deel_engage_ats_locations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:03/06/25;;
## Updated date:03/06/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: job_locations_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.job_locations_id ;;
    description: "ATS Jobs Locations ID"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "ATS Job Location organization ID"
  }

  dimension: location_id {
    type: string
    sql: ${TABLE}.location_id ;;
    description: "ATS Jobs Locations - location ID"
  }

  dimension: job_id {
    type: string
    sql: ${TABLE}.job_id ;;
    description: "ATS Jobs Locations - Job ID"
  }

  dimension_group: job_locations_created_at {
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
    sql: ${TABLE}.job_locations_created_at ;;
    description: "ATS Jobs Locations created at timestamp"
  }

  dimension: location_group_id {
    type: string
    sql: ${TABLE}.location_group_id ;;
    description: "ATS Locations - location group ID"
  }

  dimension: province_or_region_text {
    type: string
    sql: ${TABLE}.province_or_region_text ;;
    description: "ATS Locations - province/ region text"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "ATS Locations - name of location"
  }

  dimension: city {
    type: string
    sql: ${TABLE}.city ;;
    description: "ATS Locations - location city"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "ATS Locations - country code"
  }

  dimension: is_remote {
    type: yesno
    sql: ${TABLE}.is_remote ;;
    description: "ATS Locations, boolean remote flag"
  }

  dimension_group: locations_created_at {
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
    sql: ${TABLE}.locations_created_at ;;
    description: "ATS Locations - location created at timestamp"
  }

##################
#---MEASURES---#
##################

  measure: count_job_locations {
    type: count_distinct
    sql: ${TABLE}.job_locations_id ;;
    description: "Count of Jobs Locations ID"
  }

  measure: count_jobs {
    type: count_distinct
    sql: ${TABLE}.job_id ;;
    description: "Count of Jobs with locations"
  }

  measure: count_location_organizations {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "Count of Location Organizations"
  }

#}

}
