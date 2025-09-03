view: fact_mobility_vendors {
  sql_table_name: 
   -- if dev -- dev_analytics.mobility.fact_mobility_vendors
   -- if prod -- analytics.mobility.fact_mobility_vendors
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'FLORIS_EEKEN' ;;
## Created date:09/02/25;;
## Updated date:09/02/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: vendor_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.vendor_id ;;
    description: "The unique identifier for the vendor and primary key."
  }

  dimension: vendor_name {
    type: string
    sql: ${TABLE}.vendor_name ;;
    description: "The name of the vendor."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The ID of the organization associated with the vendor."
  }

  dimension: onboarding_status {
    type: string
    sql: ${TABLE}.onboarding_status ;;
    description: "The onboarding status of each user profile. It indicates whether the vendor is "onboarded" or "invited" based on the presence of a user ID."
  }

  dimension_group: vendor_created_at {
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
    sql: ${TABLE}.vendor_created_at ;;
    description: "The timestamp when the vendor was created in the system."
  }

  dimension_group: vendor_updated_at {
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
    sql: ${TABLE}.vendor_updated_at ;;
    description: "The timestamp when the vendor's information was last updated in the system."
  }

  dimension_group: vendor_last_login {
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
    sql: ${TABLE}.vendor_last_login ;;
    description: "The timestamp of the vendor's last login to the system."
  }

#}

}
